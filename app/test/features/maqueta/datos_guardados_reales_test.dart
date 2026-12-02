// KNOCK-288 (spec 045, REAL-05 / CA-E05): la foto de perfil del cliente se
// guarda con PUT /me, Mi cuenta pinta lo del servidor y los contactos de
// «Avisar a alguien» viven en el almacén seguro y no se envían. Solo datos
// ficticios.
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/datos_de_visita.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/actividad/actividad.dart'
    show subidaDeFotoDePerfilProvider;
import 'package:app/features/cuenta/data/perfil_repository_api.dart';
import 'package:app/features/maqueta/datos_reales.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/verificacion_real.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

PerfilRepositoryApi _repo(ApiFalsa api) => PerfilRepositoryApi(
  transporte: api.cliente,
  url: urlApiPrueba,
  cerrarLocal: () async {},
);

ApiFalsa _servidorDePerfil({String? foto}) => ApiFalsa((p) {
  if (p.metodo == 'PUT' || p.metodo == 'GET') {
    return jsonOk(perfilJson(fotoUrl: foto));
  }
  return jsonOk(<String, Object?>{});
});

void main() {
  prepararPruebasDeMaqueta();

  group('PUT /me con la foto', () {
    test('CA_045_E05 manda la foto subida junto con el nombre', () async {
      final api = _servidorDePerfil();
      await _repo(
        api,
      ).guardarNombre('Ana López', fotoUrl: 'https://fotos.knock.test/a.jpg');
      final put = api.peticiones.lastWhere((p) => p.metodo == 'PUT');
      expect(put.json['fotoUrl'], 'https://fotos.knock.test/a.jpg');
      expect(put.json['nombre'], 'Ana López');
    });

    test('CA_045_E05 sin foto nueva conserva la del servidor y al quitarla '
        'la omite', () async {
      final api = _servidorDePerfil(foto: 'https://fotos.knock.test/b.jpg');
      final repo = _repo(api);
      await repo.guardarNombre('Ana López');
      expect(
        api.peticiones.lastWhere((p) => p.metodo == 'PUT').json['fotoUrl'],
        'https://fotos.knock.test/b.jpg',
      );
      await repo.guardarNombre('Ana López', quitarFoto: true);
      expect(
        api.peticiones
            .lastWhere((p) => p.metodo == 'PUT')
            .json
            .containsKey('fotoUrl'),
        isFalse,
      );
    });
  });

  test(
    'CA_045_E05 la etiqueta de verificación sale de GET /me/verificacion',
    () {
      String etiqueta(EstadoDeVerificacion e, {String? nivel}) =>
          etiquetaDeVerificacion(Verificacion(estado: e, nivelOtorgado: nivel));
      expect(
        etiqueta(EstadoDeVerificacion.verificada, nivel: 'completa'),
        'Verificada · validada con el INE',
      );
      expect(
        etiqueta(EstadoDeVerificacion.verificada, nivel: 'basica'),
        'Verificada · básica',
      );
      expect(etiqueta(EstadoDeVerificacion.enRevision), 'En revisión');
      expect(
        etiqueta(EstadoDeVerificacion.sinVerificar),
        startsWith('Sin verificar'),
      );
    },
  );

  testWidgets(
    'CA_045_E05 Guardar sube la foto elegida y la manda con PUT /me',
    (tester) async {
      final api = _servidorDePerfil();
      final subidas = <String>[];
      var guardado = false;
      final c = contenedorConApi(
        api,
        extra: [
          subidaDeFotosActivaProvider.overrideWithValue(true),
          subidaDeFotoDePerfilProvider.overrideWithValue((ruta) async {
            subidas.add(ruta);
            return 'https://fotos.knock.test/nueva.jpg';
          }),
        ],
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: ColoniaYGuardarReal(
                  nombre: 'Ana López',
                  nombreValido: true,
                  alNombreInvalido: () {},
                  fotoLocal: '/tmp/foto-de-prueba.jpg',
                  alGuardar: () => guardado = true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(subidas, ['/tmp/foto-de-prueba.jpg']);
      final put = api.peticiones.lastWhere((p) => p.metodo == 'PUT');
      expect(put.json['fotoUrl'], 'https://fotos.knock.test/nueva.jpg');
      expect(guardado, isTrue);
    },
  );

  Future<(ProviderContainer, ApiFalsa, AlmacenSeguroEnMemoria)> abrir(
    WidgetTester tester,
    String ruta, {
    bool esTecnico = false,
  }) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final almacen = AlmacenSeguroEnMemoria();
    final api = ApiFalsa((p) {
      if (p.ruta == 'me') {
        return jsonOk(perfilJson(fotoUrl: 'https://fotos.knock.test/c.jpg'));
      }
      if (p.ruta == 'me/verificacion') {
        return jsonOk({
          'estado': 'verificada',
          'motivo': null,
          'consejos': <Object?>[],
          'nivelOtorgado': 'completa',
          'fotos': <Object?>[],
          'enviadoEn': null,
          'puedeReintentar': false,
        });
      }
      if (p.ruta == 'conversaciones/no-leidas') return jsonOk({'total': 0});
      return jsonOk({'items': <Object?>[], 'nextCursor': null});
    });
    final c = await montarApp(
      tester,
      esTecnico: esTecnico,
      maqueta: true,
      extra: [
        urlApiProvider.overrideWithValue(urlApiPrueba),
        tokensInicialesProvider.overrideWithValue(tokensA),
        transporteHttpProvider.overrideWithValue(api.transporte),
        almacenSeguroProvider.overrideWithValue(almacen),
        canalMensajesProvider.overrideWithValue(CanalDePrueba()),
      ],
    );
    c.read(appRouterProvider).go(ruta);
    await asentarMaqueta(tester);
    return (c, api, almacen);
  }

  Future<void> cerrar(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  }

  testWidgets('CA_045_E05 Mi cuenta muestra la verificación del servidor', (
    tester,
  ) async {
    final (c, api, _) = await abrir(tester, '/cuenta', esTecnico: true);
    expect(api.llamadas, contains('GET me/verificacion'));
    expect(find.text('Verificada · validada con el INE'), findsOneWidget);
    expect(find.textContaining('Sin verificar'), findsNothing);
    await cerrar(tester, c);
  });

  testWidgets('CA_045_E05 los contactos de «Avisar a alguien» se guardan en el '
      'almacén seguro y no se envían', (tester) async {
    final (c, api, almacen) = await abrir(tester, '/m/compartir/j3');
    final antes = maq.contacts.length;
    await tester.tap(find.text('Agregar un contacto'));
    await asentarMaqueta(tester);
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), 'Mamá');
    await tester.enterText(campos.at(1), '7715550142');
    await asentarMaqueta(tester);
    await tester.tap(find.text('Guardar'));
    await asentarMaqueta(tester);

    expect(almacen.contenido[claveContactosConfianza], contains('7715550142'));
    expect(maq.contacts, hasLength(antes));
    expect(
      api.peticiones.where((p) => p.cuerpo.contains('7715550142')),
      isEmpty,
    );
    await cerrar(tester, c);
  });
}
