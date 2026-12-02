// KNOCK-288 (spec 045, REAL-01 y REAL-07 / CA-E01 y CA-E07): en modo tienda
// (maqueta encendida, API válida y sesión, de cliente y de técnico) el router
// no monta ninguna pantalla simulada ni programa lo del estado de ejemplo.
// Solo datos ficticios.
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/pantallas_actividad.dart' show ChatScreen;
import 'package:app/features/maqueta/pantallas_buscar.dart'
    show AsistenteScreen;
import 'package:app/features/maqueta/pantallas_tecnico.dart'
    show TecChatScreen, TrabajoMaqueta;
import 'package:app/features/maqueta/pantallas_tecnico2.dart'
    show CerrarScreen, CotizarScreen, IniciarScreen, PerfilEditarScreen;
import 'package:app/features/mensajes/mensajes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

/// Las pantallas y ramas de ejemplo: ninguna debe montarse en modo tienda.
final _simuladas = <Type>[
  ChatScreen,
  TecChatScreen,
  TrabajoMaqueta,
  AsistenteScreen,
  CotizarScreen,
  IniciarScreen,
  CerrarScreen,
  PerfilEditarScreen,
];

const _rutasDelCliente = [
  '/inicio',
  '/explorar',
  '/actividad',
  '/cuenta',
  '/cuenta/configuracion',
  '/m/buscar',
  '/m/solicitar',
  '/m/asistente',
  '/m/mensajes',
  '/m/mi-casa',
  '/m/confianza',
  '/m/avisos',
  '/m/avisos-config',
  '/m/privacidad',
  '/m/chat/j1',
  '/m/terminos',
];

const _rutasDelTecnico = [
  '/trabajo',
  '/m/tecnico/mensajes',
  '/m/tecnico/perfil',
  '/m/tecnico/reputacion',
  '/m/tecnico/verificacion',
  '/m/tecnico/cotizar/s1',
  '/m/tecnico/iniciar/v1',
  '/m/tecnico/cerrar/v1',
  '/m/tecnico/chat/c1/r1',
];

Future<void> _recorrer(
  WidgetTester tester,
  List<String> rutas, {
  required bool esTecnico,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  // Parte sin lo de ejemplo que las pruebas de la maqueta cargan por omisión.
  maq
    ..resetAll()
    ..pv.reqs.clear();
  maq.pv.after = null;
  final api = ApiFalsa((p) {
    if (p.ruta == 'conversaciones/no-leidas') return jsonOk({'total': 0});
    if (p.ruta == 'me') return jsonOk(perfilJson());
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
      canalMensajesProvider.overrideWithValue(CanalDePrueba()),
    ],
  );
  for (final ruta in rutas) {
    c.read(appRouterProvider).go(ruta);
    await asentarMaqueta(tester);
    for (final tipo in _simuladas) {
      expect(
        find.byType(tipo, skipOffstage: false),
        findsNothing,
        reason: 'se montó $tipo en $ruta',
      );
    }
    // Nada del estado de ejemplo: ni siembra ni acción pendiente.
    expect(maq.pv.reqs, isEmpty, reason: 'se sembró en $ruta');
    expect(maq.pv.after, isNull, reason: 'acción simulada en $ruta');
    expect(maq.tieneTemporizadores, isFalse, reason: 'temporizador en $ruta');
    expect(
      maq.jobs.where((j) => !j.real),
      isEmpty,
      reason: 'trabajo de ejemplo en $ruta',
    );
  }
  await tester.pumpWidget(const SizedBox());
  c.dispose();
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_E07 control: sin API el detector sí ve la pantalla '
      'simulada', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final c = await montarApp(tester, esTecnico: false, maqueta: true);
    c.read(appRouterProvider).go('/m/chat/rm');
    await asentarMaqueta(tester);
    expect(find.byType(ChatScreen), findsOneWidget);
  });

  testWidgets(
    'CA_045_E01 CA_045_E07 modo tienda con sesión de cliente: ninguna pantalla '
    'simulada',
    (tester) async {
      await _recorrer(tester, _rutasDelCliente, esTecnico: false);
    },
  );

  testWidgets(
    'CA_045_E01 CA_045_E07 modo tienda con sesión de técnico: ninguna pantalla '
    'simulada ni siembra',
    (tester) async {
      await _recorrer(tester, [
        ..._rutasDelCliente,
        ..._rutasDelTecnico,
      ], esTecnico: true);
    },
  );
}
