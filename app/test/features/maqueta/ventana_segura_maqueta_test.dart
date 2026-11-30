// Spec 048, parte A (KNOCK-266): las pantallas de su §7 marcan la ventana
// como segura en la app tal como arranca (modo maqueta, spec 045) y las demás
// no; la marca se quita al regresar, con el gesto de regresar y al cerrar
// sesión. Enmiendas firmadas de las specs 016 y 018 (CA-E01).
import 'package:app/core/plataforma/ventana_segura.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/rutas_maqueta.dart';
import '../../soporte/ventana_segura_falsa.dart';

/// Rutas de la maqueta que son pantallas de la lista de §7.
const _sensibles = {
  // Visita del cliente con el código de 4 dígitos (spec 016).
  '/m/visita/j3',
  // Datos de la cuenta, exportación y eliminación (spec 029).
  '/m/privacidad',
  '/m/eliminar/1',
  '/m/eliminar/2',
  // Sin sesión, el ejemplo de la verificación es su flujo de captura (018).
  '/m/tecnico/verificacion',
  // El técnico captura el código de la visita (spec 016).
  '/m/tecnico/iniciar/vr1',
};

/// Las que §7 deja fuera a propósito (CA-02).
const _fueraDeLaLista = {
  '/m/chat/rm': 'el chat',
  '/m/tecnico/chat/ml/r1': 'el chat del técnico',
  '/m/buscar': 'la búsqueda',
  '/m/comparar/j1': 'las cotizaciones',
  '/m/experto/rm': 'el perfil público',
  '/m/avisos': 'los avisos',
  '/m/mi-casa': '«Mi casa y mi auto»',
};

Future<(ProviderContainer, VentanaSeguraFalsa)> _abrir(
  WidgetTester tester, {
  bool sesionIniciada = true,
  bool esTecnico = true,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  final ventana = VentanaSeguraFalsa();
  final c = await montarApp(
    tester,
    esTecnico: esTecnico,
    maqueta: true,
    sesionIniciada: sesionIniciada,
    extra: [ventanaSeguraProvider.overrideWithValue(ventana)],
  );
  return (c, ventana);
}

bool _marcada(ProviderContainer c) =>
    c.read(contadorDeVentanaSeguraProvider).marcada;

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto).last);
  await tester.pump();
  await tester.tap(find.text(texto).last);
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta();

  group('CA_048_01 y CA_048_02 cada pantalla de la maqueta', () {
    for (final (ruta, texto) in pantallasMaqueta) {
      final sensible = _sensibles.contains(ruta);
      final caso = sensible ? 'CA_048_01' : 'CA_048_02';
      testWidgets('$caso $ruta ${sensible ? 'marca' : 'no marca'} la ventana', (
        tester,
      ) async {
        final (c, ventana) = await _abrir(tester);
        c.read(appRouterProvider).go(ruta);
        await asentarMaqueta(tester);
        expect(find.textContaining(texto), findsWidgets, reason: ruta);
        expect(_marcada(c), sensible, reason: ruta);
        expect(ventana.marcada, sensible, reason: ruta);
      });
    }

    test('CA_048_02 las pantallas fuera de §7 están en el recorrido', () {
      final rutas = pantallasMaqueta.map((p) => p.$1).toSet();
      for (final ruta in [..._fueraDeLaLista.keys, ..._sensibles]) {
        expect(rutas, contains(ruta));
      }
      expect(_sensibles.intersection(_fueraDeLaLista.keys.toSet()), isEmpty);
    });
  });

  testWidgets('CA_018_E01 consentimiento, captura y revisión marcan la '
      'ventana y se quita al salir del flujo', (tester) async {
    final (c, ventana) = await _abrir(tester);
    final router = c.read(appRouterProvider);
    router.go('/m/tecnico/verificacion/enviar');
    await asentarMaqueta(tester);
    expect(_marcada(c), isTrue);
    expect(ventana.llamadas, [true]);

    router.go('/m/tecnico/pendiente');
    await asentarMaqueta(tester);
    expect(_marcada(c), isFalse);
    expect(ventana.llamadas, [true, false]);
  });

  testWidgets('CA_016_E01 la visita del cliente y la captura del técnico '
      'marcan la ventana y se quita al salir', (tester) async {
    final (c, ventana) = await _abrir(tester);
    final router = c.read(appRouterProvider);
    for (final ruta in ['/m/visita/j3', '/m/tecnico/iniciar/vr1']) {
      router.go(ruta);
      await asentarMaqueta(tester);
      expect(_marcada(c), isTrue, reason: ruta);
      router.go('/inicio');
      await asentarMaqueta(tester);
      expect(_marcada(c), isFalse, reason: ruta);
    }
    expect(ventana.llamadas, [true, false, true, false]);
  });

  group('CA_048_03 pantallas apiladas, regresar y cerrar sesión', () {
    testWidgets('CA_048_03 dos pantallas sensibles apiladas: al cerrar la de '
        'arriba sigue la marca y con el gesto de regresar se quita', (
      tester,
    ) async {
      final (c, ventana) = await _abrir(tester);
      final router = c.read(appRouterProvider);
      router.push('/m/eliminar/1').ignore();
      await asentarMaqueta(tester);
      router.push('/m/eliminar/2').ignore();
      await asentarMaqueta(tester);
      expect(c.read(contadorDeVentanaSeguraProvider).abiertas, 2);

      router.pop();
      await asentarMaqueta(tester);
      expect(_marcada(c), isTrue);

      // El gesto o botón de regresar de Android.
      await tester.binding.handlePopRoute();
      await asentarMaqueta(tester);
      expect(_marcada(c), isFalse);
      expect(ventana.llamadas, [true, false]);
    });

    testWidgets('CA_048_03 una pantalla no sensible encima de una sensible '
        'no quita la marca', (tester) async {
      final (c, _) = await _abrir(tester);
      final router = c.read(appRouterProvider);
      router.push('/m/privacidad').ignore();
      await asentarMaqueta(tester);
      router.push('/m/aviso-privacidad').ignore();
      await asentarMaqueta(tester);
      expect(_marcada(c), isTrue);
      router.pop();
      await asentarMaqueta(tester);
      expect(_marcada(c), isTrue);
    });

    testWidgets('CA_048_03 al cerrar sesión se quita la marca', (tester) async {
      final (c, ventana) = await _abrir(tester);
      c.read(appRouterProvider).push('/m/privacidad').ignore();
      await asentarMaqueta(tester);
      expect(_marcada(c), isTrue);

      c.read(sesionIniciadaProvider.notifier).cerrar();
      await asentarMaqueta(tester);
      expect(ubicacion(c), isNot('/m/privacidad'));
      expect(_marcada(c), isFalse);
      expect(ventana.llamadas.last, isFalse);
    });

    // Solo se revisa la hoja abierta: al cerrarla, «Mis datos» libera sus
    // controladores antes de que termine la animación (comportamiento previo
    // de la maqueta, fuera de esta spec). El cierre de una hoja sensible lo
    // cubre `pantalla_sensible_test.dart`.
    testWidgets('CA_048_01 la hoja «Mis datos» marca la ventana', (
      tester,
    ) async {
      final (c, ventana) = await _abrir(tester);
      c.read(appRouterProvider).go('/cuenta');
      await asentarMaqueta(tester);
      expect(_marcada(c), isFalse);

      await _tocar(tester, 'Mis datos');
      expect(find.text('Guardar cambios'), findsOneWidget);
      expect(_marcada(c), isTrue);
      expect(ventana.llamadas, [true]);
    });
  });

  group('CA_048_01 código de SMS de la entrada', () {
    testWidgets('CA_048_01 solo el paso del código marca la ventana', (
      tester,
    ) async {
      final (c, ventana) = await _abrir(
        tester,
        sesionIniciada: false,
        esTecnico: false,
      );
      expect(find.text('Entra con tu celular'), findsOneWidget);
      expect(_marcada(c), isFalse);

      await tester.enterText(find.byType(TextField).first, '7712345678');
      await tester.pump();
      await _tocar(tester, 'Enviarme el código');
      expect(find.text('Escribe el código'), findsOneWidget);
      expect(_marcada(c), isTrue);

      await _tocar(tester, 'Cambiar número');
      expect(find.text('Escribe el código'), findsNothing);
      expect(_marcada(c), isFalse);
      expect(ventana.llamadas, [true, false]);
    });
  });
}
