// Spec 049 (parte B) y su enmienda de política proporcionada (KNOCK-288):
// señales locales de teléfono o app modificados. El canal es simulado.
import 'package:app/core/plataforma/integridad_dispositivo.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:app/core/red/app_check.dart';
import 'package:app/core/red/diagnostico_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Integridad implements IntegridadDeDispositivo {
  _Integridad(this.senales);

  SenalesDeDispositivo senales;
  int lecturas = 0;
  String? firma;

  @override
  Future<SenalesDeDispositivo> leer({String? firmaEsperada}) async {
    lecturas++;
    firma = firmaEsperada;
    return senales;
  }
}

const _su = SenalesDeDispositivo(
  clavesDePrueba: Senal.no,
  binarioSu: Senal.si,
  appDepurable: Senal.no,
  firmaDistinta: Senal.sinDato,
  instalador: 'tienda',
);

ProviderContainer _contenedor({
  required _Integridad integridad,
  bool observar = false,
  PoliticaDeDispositivo politica = PoliticaDeDispositivo.observar,
  AlmacenObservacionEnMemoria? almacen,
}) {
  final c = ProviderContainer(
    overrides: [
      integridadDeDispositivoProvider.overrideWithValue(integridad),
      observarDispositivoActivoProvider.overrideWithValue(observar),
      politicaDeDispositivoProvider.overrideWithValue(politica),
      almacenObservacionProvider.overrideWithValue(
        almacen ?? AlmacenObservacionEnMemoria(),
      ),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

class _ProveedorFalso implements ProveedorDeAppCheck {
  _ProveedorFalso(this.resultado);

  final Future<String?> Function() resultado;

  @override
  Future<String?> token() => resultado();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CA_049_07 sin el interruptor no se recoge nada', () {
    test(
      'sin interruptor y con política observar no se lee el canal',
      () async {
        final integridad = _Integridad(_su);
        final almacen = AlmacenObservacionEnMemoria();
        final c = _contenedor(integridad: integridad, almacen: almacen);

        expect(await c.read(senalesDeDispositivoProvider.future), isNull);
        expect(integridad.lecturas, 0);
        expect(await almacen.leer(), isEmpty);
        expect(c.read(avisoDeDispositivoVisibleProvider), isFalse);
        expect(c.read(accionesSensiblesLimitadasProvider), isFalse);
      },
    );

    test('los interruptores de compilación valen apagado por omisión', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(observarDispositivoActivoProvider), isFalse);
      expect(
        c.read(politicaDeDispositivoProvider),
        PoliticaDeDispositivo.observar,
      );
      expect(c.read(firmaEsperadaProvider), isNull);
    });
  });

  group('CA_049_08 las cinco señales', () {
    test('encendido lee las cinco señales, pasa la firma esperada y anota '
        'solo resultados', () async {
      final integridad = _Integridad(_su);
      final almacen = AlmacenObservacionEnMemoria();
      final c = ProviderContainer(
        overrides: [
          integridadDeDispositivoProvider.overrideWithValue(integridad),
          observarDispositivoActivoProvider.overrideWithValue(true),
          firmaEsperadaProvider.overrideWithValue('abc123'),
          almacenObservacionProvider.overrideWithValue(almacen),
        ],
      );
      addTearDown(c.dispose);

      final senales = await c.read(senalesDeDispositivoProvider.future);
      expect(senales!.binarioSu, Senal.si);
      expect(integridad.firma, 'abc123');
      final datos = await almacen.leer();
      expect(datos.keys.toSet(), {
        'dispositivo_claves_de_prueba',
        'dispositivo_binario_su',
        'dispositivo_app_depurable',
        'dispositivo_firma_distinta',
        'dispositivo_instalador',
        'fecha',
        'version',
      });
      expect(datos['dispositivo_binario_su'], 'si');
      expect(datos['dispositivo_firma_distinta'], 'sin_dato');
      // CA_049_10: ni identificadores ni rutas.
      for (final v in datos.values) {
        expect(v, isNot(contains('/')));
      }
    });

    test('un valor desconocido o un canal roto valen sin_dato', () {
      final s = SenalesDeDispositivo.desdeCanal({
        'claves_de_prueba': 'quizá',
        'binario_su': 'si',
        'instalador': '/ruta/rara',
      });
      expect(s.clavesDePrueba, Senal.sinDato);
      expect(s.binarioSu, Senal.si);
      expect(s.instalador, 'sin_dato');
      expect(SenalesDeDispositivo.desdeCanal(null).aTexto().values.toSet(), {
        'sin_dato',
      });
    });

    test('el canal knock/integridad se llama con la firma y un fallo da '
        'sin_dato', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final llamadas = <MethodCall>[];
      final mensajero =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      mensajero.setMockMethodCallHandler(
        const MethodChannel('knock/integridad'),
        (llamada) async {
          llamadas.add(llamada);
          return {
            'claves_de_prueba': 'si',
            'binario_su': 'no',
            'app_depurable': 'no',
            'firma_distinta': 'no',
            'instalador': 'otro',
          };
        },
      );
      addTearDown(
        () => mensajero.setMockMethodCallHandler(
          const MethodChannel('knock/integridad'),
          null,
        ),
      );

      final s = await const IntegridadDeDispositivoAndroid().leer(
        firmaEsperada: 'ff',
      );
      expect(llamadas.single.method, 'senales');
      expect(llamadas.single.arguments, {'firmaEsperada': 'ff'});
      expect(s.clavesDePrueba, Senal.si);
      expect(s.instalador, 'otro');

      mensajero.setMockMethodCallHandler(
        const MethodChannel('knock/integridad'),
        (_) async => throw PlatformException(code: 'x'),
      );
      expect(
        (await const IntegridadDeDispositivoAndroid().leer())
            .aTexto()
            .values
            .toSet(),
        {'sin_dato'},
      );
    });
  });

  group('política proporcionada (enmienda de la 049)', () {
    test('evaluarRiesgo: root, firma o depurable es alto; claves de prueba o '
        'otro instalador es medio; sin_dato nunca cuenta', () {
      expect(evaluarRiesgo(_su), RiesgoDeDispositivo.alto);
      expect(
        evaluarRiesgo(const SenalesDeDispositivo(firmaDistinta: Senal.si)),
        RiesgoDeDispositivo.alto,
      );
      expect(
        evaluarRiesgo(const SenalesDeDispositivo(appDepurable: Senal.si)),
        RiesgoDeDispositivo.alto,
      );
      expect(
        evaluarRiesgo(
          const SenalesDeDispositivo(appDepurable: Senal.si),
          esDepuracion: true,
        ),
        RiesgoDeDispositivo.bajo,
      );
      expect(
        evaluarRiesgo(const SenalesDeDispositivo(clavesDePrueba: Senal.si)),
        RiesgoDeDispositivo.medio,
      );
      expect(
        evaluarRiesgo(const SenalesDeDispositivo(instalador: 'otro')),
        RiesgoDeDispositivo.medio,
      );
      expect(
        evaluarRiesgo(const SenalesDeDispositivo()),
        RiesgoDeDispositivo.bajo,
      );
    });

    test('CA_049_E09 el teléfono de pruebas con microG (claves de prueba, otro '
        'instalador) solo da riesgo medio: ni aviso ni límites', () async {
      const microG = SenalesDeDispositivo(
        clavesDePrueba: Senal.si,
        binarioSu: Senal.no,
        appDepurable: Senal.no,
        instalador: 'otro',
      );
      final c = _contenedor(
        integridad: _Integridad(microG),
        politica: PoliticaDeDispositivo.limitar,
      );
      await c.read(senalesDeDispositivoProvider.future);
      expect(c.read(riesgoDeDispositivoProvider), RiesgoDeDispositivo.medio);
      expect(c.read(avisoDeDispositivoVisibleProvider), isFalse);
      expect(c.read(accionesSensiblesLimitadasProvider), isFalse);
    });

    test(
      'CA_049_E09 observar: con root solo se observa, nada cambia',
      () async {
        final c = _contenedor(integridad: _Integridad(_su), observar: true);
        await c.read(senalesDeDispositivoProvider.future);
        expect(c.read(avisoDeDispositivoVisibleProvider), isFalse);
        expect(c.read(accionesSensiblesLimitadasProvider), isFalse);
      },
    );

    test('CA_049_E10 aviso: con riesgo alto avisa pero no limita', () async {
      final c = _contenedor(
        integridad: _Integridad(_su),
        politica: PoliticaDeDispositivo.aviso,
      );
      await c.read(senalesDeDispositivoProvider.future);
      expect(c.read(avisoDeDispositivoVisibleProvider), isTrue);
      expect(c.read(accionesSensiblesLimitadasProvider), isFalse);
    });

    test('CA_049_E11 limitar: con riesgo alto avisa y limita solo acciones sensibles, '
        'sin cerrar sesión', () async {
      final c = _contenedor(
        integridad: _Integridad(_su),
        politica: PoliticaDeDispositivo.limitar,
      );
      await c.read(senalesDeDispositivoProvider.future);
      expect(c.read(avisoDeDispositivoVisibleProvider), isTrue);
      expect(c.read(accionesSensiblesLimitadasProvider), isTrue);
    });

    test('la política se decide al compilar y cualquier valor raro es '
        'observar', () {
      expect(
        PoliticaDeDispositivo.desdeTexto('limitar'),
        PoliticaDeDispositivo.limitar,
      );
      expect(
        PoliticaDeDispositivo.desdeTexto('aviso'),
        PoliticaDeDispositivo.aviso,
      );
      expect(
        PoliticaDeDispositivo.desdeTexto('bloquear'),
        PoliticaDeDispositivo.observar,
      );
      expect(
        PoliticaDeDispositivo.desdeTexto(''),
        PoliticaDeDispositivo.observar,
      );
    });
  });

  group('diagnóstico de App Check (spec 050, §5)', () {
    Future<Map<String, String>> correr(
      Future<String?> Function() token, {
      bool diagnostico = true,
      bool conProveedor = true,
    }) async {
      final almacen = AlmacenObservacionEnMemoria();
      final c = ProviderContainer(
        overrides: [
          diagnosticoDeSeguridadActivoProvider.overrideWithValue(diagnostico),
          almacenObservacionProvider.overrideWithValue(almacen),
          proveedorDeAppCheckProvider.overrideWithValue(
            conProveedor ? _ProveedorFalso(token) : null,
          ),
        ],
      );
      addTearDown(c.dispose);
      await anotarResultadoDeAppCheck(c.read(_ref));
      return almacen.leer();
    }

    test('anota token_obtenido, sin_token y error, nunca el token', () async {
      final bueno = await correr(() async => 'TOKEN-SECRETO');
      expect(bueno['app_check'], 'token_obtenido');
      expect(bueno.values, isNot(contains('TOKEN-SECRETO')));
      expect((await correr(() async => null))['app_check'], 'sin_token');
      expect(
        (await correr(() async => throw StateError('x')))['app_check'],
        'error',
      );
    });

    test('CA_050_01 sin diagnóstico o sin proveedor no hace nada', () async {
      expect(await correr(() async => 'T', diagnostico: false), isEmpty);
      expect(await correr(() async => 'T', conProveedor: false), isEmpty);
    });
  });
}

final _ref = Provider<Ref>((ref) => ref);
