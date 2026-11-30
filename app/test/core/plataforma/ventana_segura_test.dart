// Spec 048, parte A (KNOCK-266): contador compartido de la ventana segura,
// interruptor BLOQUEO_CAPTURAS y canal `knock/pantalla` sin errores.
import 'dart:io';

import 'package:app/core/config/bloqueo_de_capturas.dart';
import 'package:app/core/plataforma/ventana_segura.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/ventana_segura_falsa.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CA_048_03 contador de pantallas sensibles', () {
    test('CA_048_03 marca al entrar a la primera y desmarca al salir de la '
        'última', () {
      final ventana = VentanaSeguraFalsa();
      final contador = ContadorDeVentanaSegura(ventana, activo: true);

      contador.entrar();
      expect(contador.marcada, isTrue);
      expect(ventana.llamadas, [true]);

      // Una segunda pantalla (apilada, diálogo u hoja) no vuelve a marcar.
      contador.entrar();
      expect(ventana.llamadas, [true]);

      // Al cerrar la de arriba la marca sigue.
      contador.salir();
      expect(contador.marcada, isTrue);
      expect(ventana.llamadas, [true]);

      contador.salir();
      expect(contador.marcada, isFalse);
      expect(ventana.llamadas, [true, false]);
    });

    test('CA_048_03 un salir de más no deja el contador en negativo', () {
      final ventana = VentanaSeguraFalsa();
      final contador = ContadorDeVentanaSegura(ventana, activo: true)..salir();
      expect(contador.abiertas, 0);
      expect(ventana.llamadas, isEmpty);

      contador.entrar();
      expect(ventana.llamadas, [true]);
      contador
        ..salir()
        ..salir();
      expect(contador.abiertas, 0);
      expect(ventana.llamadas, [true, false]);
    });

    test('CA_048_03 volver a entrar después de salir marca otra vez', () {
      final ventana = VentanaSeguraFalsa();
      ContadorDeVentanaSegura(ventana, activo: true)
        ..entrar()
        ..salir()
        ..entrar();
      expect(ventana.llamadas, [true, false, true]);
    });

    test('CA_048_03 el provider comparte un solo contador', () {
      final ventana = VentanaSeguraFalsa();
      final contenedor = ProviderContainer(
        overrides: [ventanaSeguraProvider.overrideWithValue(ventana)],
      );
      addTearDown(contenedor.dispose);
      contenedor.read(contadorDeVentanaSeguraProvider).entrar();
      contenedor.read(contadorDeVentanaSeguraProvider).entrar();
      expect(contenedor.read(contadorDeVentanaSeguraProvider).abiertas, 2);
      expect(ventana.llamadas, [true]);
    });
  });

  group('CA_048_04 interruptor BLOQUEO_CAPTURAS', () {
    test('CA_048_04 sin definirlo, el bloqueo está encendido', () {
      // `flutter test` corre sin --dart-define: es el valor por omisión.
      expect(bloqueoDeCapturasDeCompilacion, isTrue);
      final contenedor = ProviderContainer();
      addTearDown(contenedor.dispose);
      expect(contenedor.read(bloqueoDeCapturasActivoProvider), isTrue);
      expect(contenedor.read(contadorDeVentanaSeguraProvider).activo, isTrue);
    });

    test('CA_048_04 se lee de BLOQUEO_CAPTURAS con true por omisión', () {
      final codigo = File('lib/core/config/bloqueo_de_capturas.dart')
          .readAsStringSync();
      expect(
        codigo,
        matches(
          RegExp(
            r"bool\.fromEnvironment\(\s*'BLOQUEO_CAPTURAS',\s*"
            r'defaultValue:\s*true,?\s*\)',
          ),
        ),
      );
    });

    test('CA_048_04 apagado, ninguna pantalla marca la ventana', () {
      final ventana = VentanaSeguraFalsa();
      final contenedor = ProviderContainer(
        overrides: [
          ventanaSeguraProvider.overrideWithValue(ventana),
          bloqueoDeCapturasActivoProvider.overrideWithValue(false),
        ],
      );
      addTearDown(contenedor.dispose);
      final contador = contenedor.read(contadorDeVentanaSeguraProvider)
        ..entrar()
        ..entrar()
        ..salir()
        ..salir();
      expect(contador.marcada, isFalse);
      expect(ventana.llamadas, isEmpty);
    });

    test('CA_048_04 el flujo de publicación no define BLOQUEO_CAPTURAS', () {
      // Solo se lee: `.github/` es un archivo protegido.
      final flujo = File('../.github/workflows/publish-android.yml')
          .readAsStringSync();
      expect(flujo, contains('flutter build appbundle'));
      expect(flujo, isNot(contains('BLOQUEO_CAPTURAS')));
    });
  });

  group('CA_048_05 canal knock/pantalla sin errores', () {
    test(
      'CA_048_05 manda ventanaSegura con el booleano por el canal',
      () async {
        final llamadas = <MethodCall>[];
        simularCanalDePantalla((llamada) async {
          llamadas.add(llamada);
          return null;
        });

        await const VentanaSeguraAndroid().marcar(segura: true);
        await const VentanaSeguraAndroid().marcar(segura: false);

        expect(llamadas.map((l) => l.method), [
          'ventanaSegura',
          'ventanaSegura',
        ]);
        expect(llamadas.map((l) => l.arguments), [true, false]);
      },
    );

    test('CA_048_05 sin canal (pruebas) no lanza', () async {
      await const VentanaSeguraAndroid().marcar(segura: true);
      await const VentanaSeguraAndroid().marcar(segura: false);
    });

    test('CA_048_05 un fallo del canal no lanza', () async {
      simularCanalDePantalla(
        (llamada) async => throw PlatformException(code: 'fallo'),
      );
      await const VentanaSeguraAndroid().marcar(segura: true);
      await const VentanaSeguraAndroid().marcar(segura: false);
    });

    test('CA_048_05 en iOS no llama al canal ni lanza', () async {
      final llamadas = <MethodCall>[];
      simularCanalDePantalla((llamada) async {
        llamadas.add(llamada);
        return null;
      });
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await const VentanaSeguraAndroid().marcar(segura: true);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
      expect(llamadas, isEmpty);
    });

    test('CA_048_05 el contador sigue bien aunque el canal falle', () async {
      simularCanalDePantalla(
        (llamada) async => throw PlatformException(code: 'fallo'),
      );
      final contador = ContadorDeVentanaSegura(
        const VentanaSeguraAndroid(),
        activo: true,
      )..entrar();
      expect(contador.marcada, isTrue);
      contador.salir();
      expect(contador.marcada, isFalse);
      // Deja terminar las llamadas al canal que fallan.
      await Future<void>.delayed(Duration.zero);
    });
  });

  test('CA_048_01 MainActivity pone y quita FLAG_SECURE en ventanaSegura y '
      'conserva los otros métodos del canal', () {
    final actividad = File(
      'android/app/src/main/kotlin/app/knock/mobile/MainActivity.kt',
    ).readAsStringSync();
    expect(actividad, contains('"knock/pantalla"'));
    expect(actividad, contains('"ventanaSegura" ->'));
    expect(
      actividad,
      contains('window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)'),
    );
    expect(
      actividad,
      contains('window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)'),
    );
    expect(actividad, contains('"capturaEnRecientes" ->'));
    expect(actividad, contains('"modoNoche" ->'));
  });
}
