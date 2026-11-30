// Spec 048, parte A (KNOCK-266): `PantallaSensible` con el canal simulado:
// marca al montarse y avisa al contador compartido al quitarse, también con
// diálogos u hojas encima y con el gesto de regresar.
import 'package:app/core/config/bloqueo_de_capturas.dart';
import 'package:app/core/plataforma/ventana_segura.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/widgets/pantalla_sensible.dart';
import 'package:app/features/entrada/presentation/codigo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/ventana_segura_falsa.dart';

final _llave = GlobalKey<NavigatorState>();

Widget _pantalla(String texto, {bool sensible = false}) {
  final cuerpo = Scaffold(body: Text(texto));
  return sensible ? PantallaSensible(child: cuerpo) : cuerpo;
}

Future<ProviderContainer> _montar(
  WidgetTester tester,
  VentanaSegura ventana, {
  Widget? inicio,
  bool activo = true,
}) async {
  final c = ProviderContainer(
    overrides: [
      ventanaSeguraProvider.overrideWithValue(ventana),
      bloqueoDeCapturasActivoProvider.overrideWithValue(activo),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        navigatorKey: _llave,
        home: inicio ?? _pantalla('inicio'),
      ),
    ),
  );
  return c;
}

Future<void> _abrir(WidgetTester tester, Widget pantalla) async {
  _llave.currentState!
      .push(MaterialPageRoute<void>(builder: (_) => pantalla))
      .ignore();
  await tester.pumpAndSettle();
}

bool _marcada(ProviderContainer c) =>
    c.read(contadorDeVentanaSeguraProvider).marcada;

void main() {
  group('CA_048_01 una pantalla sensible marca la ventana', () {
    testWidgets('CA_048_01 manda ventanaSegura true por el canal al entrar y '
        'false al salir', (tester) async {
      final llamadas = <MethodCall>[];
      simularCanalDePantalla((llamada) async {
        llamadas.add(llamada);
        return null;
      });
      final c = await _montar(tester, const VentanaSeguraAndroid());
      await _abrir(tester, _pantalla('código', sensible: true));
      expect(_marcada(c), isTrue);

      _llave.currentState!.pop();
      await tester.pumpAndSettle();
      expect(_marcada(c), isFalse);
      expect(llamadas.map((l) => (l.method, l.arguments)), [
        ('ventanaSegura', true),
        ('ventanaSegura', false),
      ]);
    });
  });

  testWidgets('CA_048_02 una pantalla fuera de la lista no marca la ventana', (
    tester,
  ) async {
    final ventana = VentanaSeguraFalsa();
    final c = await _montar(tester, ventana);
    await _abrir(tester, _pantalla('chat'));
    expect(_marcada(c), isFalse);
    expect(ventana.llamadas, isEmpty);
  });

  group('CA_048_03 lo que se abre encima no quita la marca', () {
    testWidgets('CA_048_03 dos sensibles apiladas: la marca sigue al cerrar '
        'la de arriba y se quita con el gesto de regresar', (tester) async {
      final ventana = VentanaSeguraFalsa();
      final c = await _montar(tester, ventana);
      await _abrir(tester, _pantalla('primera', sensible: true));
      await _abrir(tester, _pantalla('segunda', sensible: true));

      _llave.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('primera'), findsOneWidget);
      expect(_marcada(c), isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('inicio'), findsOneWidget);
      expect(_marcada(c), isFalse);
      expect(ventana.llamadas, [true, false]);
    });

    testWidgets('CA_048_03 un diálogo encima y cerrado no quita la marca', (
      tester,
    ) async {
      final ventana = VentanaSeguraFalsa();
      final c = await _montar(tester, ventana);
      await _abrir(tester, _pantalla('visita', sensible: true));

      showDialog<void>(
        context: _llave.currentContext!,
        builder: (_) => const AlertDialog(content: Text('¿Seguro?')),
      ).ignore();
      await tester.pumpAndSettle();
      expect(_marcada(c), isTrue);

      _llave.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('¿Seguro?'), findsNothing);
      expect(_marcada(c), isTrue);
      expect(ventana.llamadas, [true]);
    });

    testWidgets('CA_048_03 una hoja sensible sobre una sensible: al cerrar la '
        'hoja sigue la marca', (tester) async {
      final ventana = VentanaSeguraFalsa();
      final c = await _montar(tester, ventana);
      await _abrir(tester, _pantalla('mis datos', sensible: true));

      showModalBottomSheet<void>(
        context: _llave.currentContext!,
        builder: (_) => const PantallaSensible(child: Text('dirección')),
      ).ignore();
      await tester.pumpAndSettle();
      expect(c.read(contadorDeVentanaSeguraProvider).abiertas, 2);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('dirección'), findsNothing);
      expect(_marcada(c), isTrue);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_marcada(c), isFalse);
      expect(ventana.llamadas, [true, false]);
    });
  });

  testWidgets('CA_048_04 con BLOQUEO_CAPTURAS=false no se marca ninguna '
      'pantalla', (tester) async {
    final ventana = VentanaSeguraFalsa();
    final c = await _montar(tester, ventana, activo: false);
    await _abrir(tester, _pantalla('código', sensible: true));
    expect(_marcada(c), isFalse);
    _llave.currentState!.pop();
    await tester.pumpAndSettle();
    expect(ventana.llamadas, isEmpty);
  });

  testWidgets('CA_048_05 en pruebas, sin canal, una pantalla sensible abre y '
      'cierra sin error', (tester) async {
    final c = await _montar(tester, const VentanaSeguraAndroid());
    await _abrir(tester, _pantalla('código', sensible: true));
    expect(find.text('código'), findsOneWidget);
    _llave.currentState!.pop();
    await tester.pumpAndSettle();
    expect(_marcada(c), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CA_048_01 sin la maqueta, el código de SMS de la entrada marca '
      'la ventana', (tester) async {
    final ventana = VentanaSeguraFalsa();
    final c = await montarApp(
      tester,
      esTecnico: false,
      sesionIniciada: false,
      extra: [ventanaSeguraProvider.overrideWithValue(ventana)],
    );
    expect(_marcada(c), isFalse);

    final router = c.read(appRouterProvider);
    router.go(Rutas.codigo, extra: '7712345678');
    await tester.pumpAndSettle();
    expect(find.byType(CodigoScreen), findsOneWidget);
    expect(_marcada(c), isTrue);

    router.go(Rutas.entrar);
    await tester.pumpAndSettle();
    expect(find.byType(CodigoScreen), findsNothing);
    expect(_marcada(c), isFalse);
    expect(ventana.llamadas, [true, false]);
  });
}
