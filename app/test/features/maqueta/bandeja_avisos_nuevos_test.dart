// Spec 034 (enmienda 2026-12-01, avisos de eliminación y recordatorio): los
// tipos `visita_recordatorio`, `cuenta_no_disponible` y `tecnico_no_disponible`
// en la bandeja. Solo datos ficticios.
import 'package:app/core/router/rutas.dart';
import 'package:app/features/maqueta/avisos_reales.dart';
import 'package:flutter/material.dart' show Icons, Scaffold, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../soporte/montar_bandeja.dart';
import '../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_034_E03 visita_recordatorio sale con su texto y al tocarlo '
      'abre la visita', (tester) async {
    final api = await montarBandeja(
      tester,
      'visita_recordatorio',
      extra: {
        'comoRol': 'cliente',
        'destino': {'tipo': 'visita', 'id': 'v-9'},
      },
      rutas: [
        GoRoute(
          path: Rutas.visita('v-9'),
          builder: (_, _) => const Scaffold(body: Text('LA-VISITA')),
        ),
      ],
    );
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('LA-VISITA'), findsOneWidget);
  });

  testWidgets('CA_034_E03 el técnico abre Trabajo, que no tiene pantalla de '
      'la visita', (tester) async {
    await montarBandeja(
      tester,
      'visita_recordatorio',
      extra: {
        'destino': {'tipo': 'visita', 'id': 'v-9'},
      },
      rutas: [
        GoRoute(
          path: Rutas.trabajo,
          builder: (_, _) => const Scaffold(body: Text('TRABAJO')),
        ),
      ],
    );

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(find.text('TRABAJO'), findsOneWidget);
  });

  testWidgets('KNOCK-288 HU-038 visita_bloqueada sale con el texto del '
      'servidor, el candado y abre la visita', (tester) async {
    final api = await montarBandeja(
      tester,
      'visita_bloqueada',
      extra: {
        'categoria': 'seguridad',
        'comoRol': 'cliente',
        'destino': {'tipo': 'visita', 'id': 'v-7'},
      },
      rutas: [
        GoRoute(
          path: Rutas.visita('v-7'),
          builder: (_, _) => const Scaffold(body: Text('LA-VISITA')),
        ),
      ],
    );
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('LA-VISITA'), findsOneWidget);
  });

  test('CA_034_E03 sin visita en el aviso no hay destino', () {
    expect(destinoDeAvisoEnBandeja('visita_recordatorio'), isNull);
  });

  for (final (tipo, icono) in [
    ('tecnico_no_disponible', Icons.person_outline),
    ('cuenta_no_disponible', Icons.lock_outline),
  ]) {
    testWidgets('CA_034_E04 $tipo se muestra con su texto, su icono y sin '
        'acciones ni destino', (tester) async {
      final api = await montarBandeja(tester, tipo);
      expect(find.text('Texto que manda el servidor'), findsOneWidget);
      expect(find.byIcon(icono), findsOneWidget);
      expect(find.text('No fui yo'), findsNothing);
      expect(destinoDeAvisoEnBandeja(tipo), isNull);

      await tester.tap(find.text('Aviso de prueba'));
      await asentarMaqueta(tester);

      expect(api.llamadas, contains('POST avisos/a1/leido'));
    });
  }
}
