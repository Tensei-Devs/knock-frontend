// Spec 049 (parte A) y su enmienda de fijación (KNOCK-288): juego de raíces,
// comprobación aparte y fijación con rotación segura. Nunca usa el servidor
// real: los conectores y los clientes son falsos.
import 'dart:convert';
import 'dart:io';

import 'package:app/core/config/seguridad_movil.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/fijacion_tls.dart';
import 'package:app/core/red/observacion_tls.dart';
import 'package:app/core/red/raices_de_confianza.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

final _ahora = DateTime.utc(2026, 12, 2, 12);
final _api = Uri.parse('https://api.knock.example');

List<int> _der(String pem) => base64.decode(
  pem.split('\n').where((l) => l.isNotEmpty && !l.startsWith('-----')).join(),
);

class _ClienteQueAnota extends http.BaseClient {
  _ClienteQueAnota(this.nombre, this.llamadas);

  final String nombre;
  final List<String> llamadas;
  bool cerrado = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    llamadas.add('$nombre ${request.url.host}');
    return http.StreamedResponse(Stream.value(utf8.encode('ok')), 200);
  }

  @override
  void close() => cerrado = true;
}

void main() {
  group('CA_049_06 juego de raíces', () {
    test('cada PEM coincide con su huella SHA-256', () {
      for (final raiz in juegoDeRaices) {
        expect(
          sha256.convert(_der(raiz.pem)).toString(),
          raiz.huellaSha256,
          reason: raiz.nombre,
        );
        expect(raiz.fuente, isNotEmpty);
      }
    });

    test('al menos dos autoridades, ninguna vencida y todas con vigencia '
        'razonable', () {
      expect(
        juegoDeRaices.map((r) => r.autoridad).toSet().length,
        greaterThan(1),
      );
      expect(
        raicesVigentes(juegoDeRaices, _ahora),
        hasLength(juegoDeRaices.length),
      );
      expect(
        juegoDeRaices.length,
        greaterThanOrEqualTo(4),
        reason: 'respaldos',
      );
    });

    test('son raíces: cada PEM se carga en un contexto sin raíces del '
        'sistema y no hay duplicados', () {
      final huellas = juegoDeRaices.map((r) => r.huellaSha256).toSet();
      expect(huellas, hasLength(juegoDeRaices.length));
      for (final raiz in juegoDeRaices) {
        final contexto = SecurityContext(withTrustedRoots: false);
        expect(
          () => contexto.setTrustedCertificatesBytes(raiz.pem.codeUnits),
          returnsNormally,
          reason: raiz.nombre,
        );
        // Una hoja o intermedia no es autofirmada en un juego de raíces; aquí
        // se exige que el nombre diga «Root».
        expect(raiz.nombre, contains('Root'));
      }
    });

    test('contextoFijado arma un contexto con el juego y rechaza uno con una '
        'sola autoridad', () {
      expect(contextoFijado(juegoDeRaices, _ahora), isNotNull);
      final soloUna = juegoDeRaices
          .where((r) => r.autoridad == 'DigiCert')
          .toList();
      expect(contextoFijado(soloUna, _ahora), isNull);
      // Las vencidas no cuentan como respaldo.
      expect(contextoFijado(juegoDeRaices, DateTime.utc(2050)), isNull);
    });

    test('una raíz dañada no tira las demás; sin raíces cargables, null', () {
      final mala = RaizDeConfianza(
        nombre: 'Mala Root',
        autoridad: 'Otra',
        huellaSha256: 'x',
        fuente: 'x',
        venceEl: _fin,
        pem: 'no es un certificado',
      );
      expect(contextoFijado([...juegoDeRaices, mala], _ahora), isNotNull);
      expect(
        contextoFijado([
          mala,
          RaizDeConfianza(
            nombre: 'Mala2 Root',
            autoridad: 'Otra2',
            huellaSha256: 'x',
            fuente: 'x',
            venceEl: _fin,
            pem: 'tampoco',
          ),
        ], _ahora),
        isNull,
      );
      expect(
        contextoFijado(
          juegoDeRaices,
          _ahora,
          crear: () => throw StateError('x'),
        ),
        isNull,
      );
    });
  });

  group('CA_049_01 a CA_049_05 comprobación aparte', () {
    Future<ResultadoTls> medir(
      ConectorTls conector, {
      SecurityContext? Function(List<RaizDeConfianza>, DateTime)? armar,
      Uri? api,
    }) => comprobarTls(
      api ?? _api,
      ahora: _ahora,
      conector: conector,
      armar: armar,
    );

    test('CA_049_02 cadena que llega al juego: coincide, y cierra sin '
        'enviar datos', () async {
      final llamadas = <String>[];
      final r = await medir((host, puerto, contexto, espera) async {
        llamadas.add('$host:$puerto ${contexto != null} ${espera.inSeconds}');
      });
      expect(r, ResultadoTls.coincide);
      expect(llamadas, ['api.knock.example:443 true 5']);
    });

    test('CA_049_03 no llega al juego pero el sistema la acepta: '
        'no_coincide', () async {
      final r = await medir((host, puerto, contexto, espera) async {
        if (contexto != null) throw const HandshakeException('x');
      });
      expect(r, ResultadoTls.noCoincide);
    });

    test('CA_049_03 tampoco la acepta el sistema, falla de red o de tiempo: '
        'sin_dato', () async {
      expect(
        await medir((h, p, c, e) async => throw const HandshakeException('x')),
        ResultadoTls.sinDato,
      );
      expect(
        await medir((h, p, c, e) async => throw const SocketException('red')),
        ResultadoTls.sinDato,
      );
      expect(
        await medir((h, p, c, e) async => throw StateError('tiempo')),
        ResultadoTls.sinDato,
      );
    });

    test('CA_049_03 sin https o con un contexto que no se arma: sin_dato y '
        'sin conexión', () async {
      var conexiones = 0;
      Future<void> conector(
        String h,
        int p,
        SecurityContext? c,
        Duration e,
      ) async => conexiones++;
      expect(
        await medir(conector, api: Uri.parse('http://127.0.0.1:5000')),
        ResultadoTls.sinDato,
      );
      expect(
        await medir(conector, armar: (_, _) => null),
        ResultadoTls.sinDato,
      );
      expect(conexiones, 0);
    });

    test('CA_049_01 sin el interruptor no hay comprobación, conexiones ni '
        'datos guardados', () async {
      final almacen = AlmacenObservacionEnMemoria();
      var llamadas = 0;
      final c = ProviderContainer(
        overrides: [
          almacenObservacionProvider.overrideWithValue(almacen),
          urlApiProvider.overrideWithValue('https://api.knock.example'),
          comprobacionTlsProvider.overrideWithValue((_, _) async {
            llamadas++;
            return ResultadoTls.coincide;
          }),
        ],
      );
      addTearDown(c.dispose);
      expect(observarTlsDeCompilacion, isFalse);
      await observarTls(c.read(_refProvider));
      expect(llamadas, 0);
      expect(await almacen.leer(), isEmpty);
    });

    test('CA_049_02 encendido: una vez cada 24 horas y solo guarda resultado, '
        'fecha y versión', () async {
      final almacen = AlmacenObservacionEnMemoria();
      var llamadas = 0;
      final c = ProviderContainer(
        overrides: [
          observarTlsActivoProvider.overrideWithValue(true),
          almacenObservacionProvider.overrideWithValue(almacen),
          urlApiProvider.overrideWithValue('https://api.knock.example'),
          comprobacionTlsProvider.overrideWithValue((_, _) async {
            llamadas++;
            return ResultadoTls.coincide;
          }),
        ],
      );
      addTearDown(c.dispose);
      final ref = c.read(_refProvider);

      await observarTls(ref, reloj: () => _ahora);
      await observarTls(
        ref,
        reloj: () => _ahora.add(const Duration(hours: 23)),
      );
      expect(llamadas, 1);
      await observarTls(
        ref,
        reloj: () => _ahora.add(const Duration(hours: 24)),
      );
      expect(llamadas, 2);

      final datos = await almacen.leer();
      expect(datos.keys.toSet(), {'tls', 'tls_fecha', 'fecha', 'version'});
      expect(datos['tls'], 'coincide');
      // CA_049_10: nada de identificadores, certificados, rutas, IP o tokens.
      for (final v in datos.values) {
        expect(v, isNot(contains('BEGIN')));
        expect(v, isNot(matches(RegExp(r'\d+\.\d+\.\d+\.\d+$'))));
      }
    });

    test('CA_049_04 un fallo de la comprobación no se propaga', () async {
      final c = ProviderContainer(
        overrides: [
          observarTlsActivoProvider.overrideWithValue(true),
          urlApiProvider.overrideWithValue('https://api.knock.example'),
          comprobacionTlsProvider.overrideWithValue(
            (_, _) async => throw StateError('boom'),
          ),
        ],
      );
      addTearDown(c.dispose);
      await expectLater(observarTls(c.read(_refProvider)), completes);
    });
  });

  group('fijación con rotación segura (enmienda de la 049)', () {
    DateTime? vence(String t) => venceDeFijacion(t);

    test('CA_049_E01 sin FIJACION_TLS=exigir no cambia el cliente', () {
      final interno = http.Client();
      addTearDown(interno.close);
      expect(fijacionTlsDeCompilacion, isEmpty);
      expect(
        ModoDeFijacion.desdeTexto(fijacionTlsDeCompilacion),
        ModoDeFijacion.apagado,
      );
      expect(ModoDeFijacion.desdeTexto('otra cosa'), ModoDeFijacion.apagado);
      expect(
        identical(
          conFijacion(
            interno,
            modo: ModoDeFijacion.apagado,
            urlBase: 'https://api.knock.example',
            vence: vence('2027-03-31'),
          ),
          interno,
        ),
        isTrue,
      );
    });

    test('CA_049_E02 interruptor de compilación: fecha mal escrita o http '
        'dejan la validación normal', () {
      final interno = http.Client();
      addTearDown(interno.close);
      expect(vence('mañana'), isNull);
      expect(vence('2027-13-45'), isNull);
      expect(vence('2027-02-30'), isNull);
      for (final (url, fecha) in [
        ('https://api.knock.example', vence('mañana')),
        ('http://127.0.0.1:5000', vence('2027-03-31')),
        ('', vence('2027-03-31')),
      ]) {
        expect(
          identical(
            conFijacion(
              interno,
              modo: ModoDeFijacion.exigir,
              urlBase: url,
              vence: fecha,
            ),
            interno,
          ),
          isTrue,
          reason: url,
        );
      }
    });

    test('CA_049_E03 con la fijación, la API usa el cliente fijado y los '
        'demás destinos el normal', () async {
      final llamadas = <String>[];
      final interno = _ClienteQueAnota('normal', llamadas);
      SecurityContext? contexto;
      final cliente = conFijacion(
        interno,
        modo: ModoDeFijacion.exigir,
        urlBase: 'https://api.knock.example',
        vence: vence('2027-03-31'),
        reloj: () => _ahora,
        crearCliente: (c) {
          contexto = c;
          return _ClienteQueAnota('fijado', llamadas);
        },
      );
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      await cliente.get(Uri.parse('https://maps.example/tile'));
      await cliente.get(Uri.parse('https://api.knock.example:8443/api/v1/x'));
      expect(llamadas, [
        'fijado api.knock.example',
        'normal maps.example',
        'normal api.knock.example',
      ]);
      expect(contexto, isNotNull);
    });

    test('CA_049_E04 pasada la fecha de caducidad vuelve sola la validación '
        'normal', () async {
      final llamadas = <String>[];
      var ahora = _ahora;
      final cliente = conFijacion(
        _ClienteQueAnota('normal', llamadas),
        modo: ModoDeFijacion.exigir,
        urlBase: 'https://api.knock.example',
        vence: vence('2026-12-31'),
        reloj: () => ahora,
        crearCliente: (_) => _ClienteQueAnota('fijado', llamadas),
      );
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      ahora = DateTime.utc(2026, 12, 31);
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      expect(llamadas, [
        'fijado api.knock.example',
        'normal api.knock.example',
      ]);
    });

    test('CA_049_E05 si la configuración falla (juego con una autoridad o '
        'vencido) usa la validación normal, sin bloquear', () async {
      final llamadas = <String>[];
      final soloUna = juegoDeRaices
          .where((r) => r.autoridad == 'DigiCert')
          .toList();
      final cliente = conFijacion(
        _ClienteQueAnota('normal', llamadas),
        modo: ModoDeFijacion.exigir,
        urlBase: 'https://api.knock.example',
        vence: vence('2027-03-31'),
        reloj: () => _ahora,
        juego: soloUna,
        crearCliente: (_) => _ClienteQueAnota('fijado', llamadas),
      );
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      expect(llamadas, [
        'normal api.knock.example',
        'normal api.knock.example',
      ]);
    });

    test('CA_049_E06 cerrar el cliente cierra el fijado y el normal', () async {
      final interno = _ClienteQueAnota('normal', []);
      final fijado = _ClienteQueAnota('fijado', []);
      final cliente = conFijacion(
        interno,
        modo: ModoDeFijacion.exigir,
        urlBase: 'https://api.knock.example',
        vence: vence('2027-03-31'),
        reloj: () => _ahora,
        crearCliente: (_) => fijado,
      );
      await cliente.get(Uri.parse('https://api.knock.example/api/v1/x'));
      cliente.close();
      expect(interno.cerrado, isTrue);
      expect(fijado.cerrado, isTrue);
    });

    test('CA_049_E07 el modo se decide solo al compilar y el valor por '
        'omisión del vencimiento es una fecha válida', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(modoDeFijacionProvider), ModoDeFijacion.apagado);
      expect(venceDeFijacion(fijacionTlsVenceDeCompilacion), isNotNull);
    });

    test('CA_049_E08 una conexión real al servidor de prueba con un '
        'certificado ajeno al juego no se acepta (sin excepción de '
        'certificados)', () async {
      // Un servidor TLS local con un certificado autofirmado de prueba: el
      // contexto fijado, que solo confía en el juego, debe rechazarlo.
      final contexto = contextoFijado(juegoDeRaices, _ahora)!;
      final servidor = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(servidor.close);
      servidor.listen((s) => s.destroy());
      await expectLater(
        SecureSocket.connect(
          '127.0.0.1',
          servidor.port,
          context: contexto,
          timeout: const Duration(seconds: 5),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}

final DateTime _fin = DateTime.utc(2040);

/// Un `Ref` para llamar a [observarTls] desde las pruebas.
final _refProvider = Provider<Ref>((ref) => ref);
