import 'dart:async';

import 'package:app/core/notificaciones/notificaciones_locales.dart';

/// Notificaciones locales de prueba: guardan lo que se les pide mostrar.
class NotificacionesLocalesFalsas implements NotificacionesLocales {
  final mostradas = <NotificacionLocal>[];
  int canceladas = 0;
  Map<String, Object?>? inicial;
  final _toques = StreamController<Map<String, Object?>>.broadcast();

  /// La persona toca una notificación con la app abierta o en segundo plano.
  void tocar(Map<String, Object?> datos) => _toques.add(datos);

  @override
  Future<void> mostrar(NotificacionLocal notificacion) async =>
      mostradas.add(notificacion);

  @override
  Future<void> cancelarTodas() async => canceladas++;

  @override
  Stream<Map<String, Object?>> get toques => _toques.stream;

  @override
  Future<Map<String, Object?>?> toqueInicial() async => inicial;
}
