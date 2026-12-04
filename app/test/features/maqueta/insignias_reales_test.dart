// KNOCK-288 (spec 045, REAL-03 / CA-E03): las insignias de la barra salen del
// servidor y el alta de técnico no siembra solicitudes de ejemplo con API.
// Solo datos ficticios.
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/widgets/globo_conversaciones.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/mensajes/mensajes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

Map<String, Object?> _recibida(String id, {bool yaCotizo = false}) => {
  'solicitudId': id,
  'oficio': {'clave': 'plo', 'nombre': 'Plomería'},
  'colonia': {'id': 'co1', 'nombre': 'Centro', 'cp': '42800'},
  'descripcion': 'Gotea la llave',
  'fotos': <Object?>[],
  'dia': '2026-11-27',
  'franja': 'tarde',
  'yaCotizo': yaCotizo,
};

ApiFalsa _api() => ApiFalsa((p) {
  if (p.ruta.startsWith('tecnicos/me/solicitudes')) {
    return jsonOk({
      'items': [
        _recibida('s1'),
        _recibida('s2'),
        _recibida('s3', yaCotizo: true),
      ],
      'nextCursor': null,
    });
  }
  if (p.ruta == 'conversaciones/no-leidas') return jsonOk({'total': 4});
  return jsonOk({'items': <Object?>[], 'nextCursor': null});
});

Future<ProviderContainer> _abrir(
  WidgetTester tester,
  ApiFalsa api, {
  required bool esTecnico,
  String ruta = '/actividad',
  Size tamano = tamanoMovil,
}) async {
  fijarPantalla(tester, tamano: tamano);
  final c = await montarApp(
    tester,
    esTecnico: esTecnico,
    maqueta: true,
    extra: [
      urlApiProvider.overrideWithValue(urlApiPrueba),
      tokensInicialesProvider.overrideWithValue(tokensA),
      transporteHttpProvider.overrideWithValue(api.transporte),
      canalMensajesProvider.overrideWithValue(CanalDePrueba()),
    ],
  );
  c.read(appRouterProvider).go(ruta);
  await asentarMaqueta(tester);
  return c;
}

/// Suelta el canal del globo para que no quede su espera de un minuto.
Future<void> _cerrar(WidgetTester tester, ProviderContainer c) async {
  await tester.pumpWidget(const SizedBox());
  c.dispose();
}

Finder _enBarra(String texto) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(texto));

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_E03 el técnico ve las solicitudes reales sin contestar '
      'en Trabajo y los no leídos reales en Actividad', (tester) async {
    final api = _api();
    final c = await _abrir(tester, api, esTecnico: true);

    expect(api.llamadas, contains('GET tecnicos/me/solicitudes'));
    expect(_enBarra('2'), findsOneWidget);
    expect(_enBarra('4'), findsOneWidget);
    await _cerrar(tester, c);
  });

  testWidgets('CA_045_E03 el cliente no pide las solicitudes del técnico', (
    tester,
  ) async {
    final api = _api();
    final c = await _abrir(tester, api, esTecnico: false);

    expect(
      api.peticiones.where((p) => p.ruta.startsWith('tecnicos/me/solicitudes')),
      isEmpty,
    );
    expect(_enBarra('4'), findsOneWidget);
    expect(_enBarra('2'), findsNothing);
    await _cerrar(tester, c);
  });

  test('CA_045_E03 con API el alta de técnico no siembra solicitudes de '
      'ejemplo', () {
    maq
      ..resetAll()
      ..conEjemplos = false;
    maq.pv.reqs.clear();
    maq.pv.register(
      name: 'Ana López',
      business: '',
      phone: '7715550142',
      cats0: {'plo'},
      otherOn: false,
      other: '',
      how: 'domicilio',
      km: '10',
      address: '',
      about: '',
      years: '',
      svcs: const <List<String>>[],
    );
    expect(maq.pv.reqs, isEmpty);
    expect(maq.pv.nuevasN, 0);
    maq.conEjemplos = true;
    maq.pv.dispose();
  });

  for (final (nombre, tamano) in [
    ('teléfono', tamanoMovil),
    ('tablet', const Size(800, 1280)),
  ]) {
    testWidgets('KNOCK-288 en Inicio ($nombre) el globo de mensajes no tapa '
        'el panel del mapa y sigue en las demás pestañas', (tester) async {
      final c = await _abrir(
        tester,
        _api(),
        esTecnico: false,
        ruta: '/inicio',
        tamano: tamano,
      );
      final globo = find.byType(GloboConversaciones);
      expect(globo, findsOneWidget);
      final caja = tester.getRect(globo);
      expect(
        (Offset.zero & tamano).contains(caja.topLeft) &&
            (Offset.zero & tamano).contains(caja.bottomRight),
        isTrue,
        reason: 'el globo queda dentro de la pantalla',
      );
      // El panel empieza en la fila de «Ver lista»; «Ver dónde están los
      // expertos» sale debajo, dentro del panel. El globo queda por encima.
      final verLista = find.text('Ver lista');
      expect(verLista, findsOneWidget);
      expect(
        caja.bottom,
        lessThanOrEqualTo(tester.getRect(verLista).top),
        reason: 'el globo no baja hasta el panel del mapa',
      );

      c.read(appRouterProvider).go('/actividad');
      await asentarMaqueta(tester);
      expect(find.byType(GloboConversaciones), findsOneWidget);
      await _cerrar(tester, c);
    });
  }
}
