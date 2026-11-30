// Doble de la ventana segura (spec 048, parte A): anota cada marca que la app
// pide a Android, sin canal nativo.
import 'package:app/core/plataforma/ventana_segura.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class VentanaSeguraFalsa implements VentanaSegura {
  /// `true` al marcar y `false` al desmarcar, en orden.
  final llamadas = <bool>[];

  /// Lo último que se pidió; sin llamadas, la ventana no está marcada.
  bool get marcada => llamadas.isNotEmpty && llamadas.last;

  @override
  Future<void> marcar({required bool segura}) async => llamadas.add(segura);
}

/// El canal nativo `knock/pantalla` de `MainActivity`.
const canalDePantalla = MethodChannel('knock/pantalla');

/// Simula el canal `knock/pantalla` con [manejador] y lo quita al terminar.
void simularCanalDePantalla(Future<Object?>? Function(MethodCall) manejador) {
  final mensajero =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  mensajero.setMockMethodCallHandler(canalDePantalla, manejador);
  addTearDown(() => mensajero.setMockMethodCallHandler(canalDePantalla, null));
}
