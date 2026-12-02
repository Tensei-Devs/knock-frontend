import 'dart:convert';

import 'package:app/core/config/version_de_la_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Clave de las observaciones locales (spec 049, §5). Solo resultados, fecha y
/// versión de la app: ningún identificador, certificado, ruta, IP ni token
/// (CA-10). No es sensible y no decide nada. Se borra al cerrar sesión.
const String claveObservacion = 'knock.observacion';

abstract interface class AlmacenObservacion {
  /// Lo guardado, o vacío si no hay nada o está dañado.
  Future<Map<String, String>> leer();

  /// Guarda [valores] junto con la fecha y la versión de la app.
  Future<void> anotar(Map<String, String> valores, DateTime ahora);

  Future<void> borrar();
}

class AlmacenObservacionEnMemoria implements AlmacenObservacion {
  Map<String, String> _datos = {};

  @override
  Future<Map<String, String>> leer() async => Map.of(_datos);

  @override
  Future<void> anotar(Map<String, String> valores, DateTime ahora) async {
    _datos = {
      ..._datos,
      ...valores,
      'fecha': ahora.toUtc().toIso8601String(),
      'version': versionDeLaApp,
    };
  }

  @override
  Future<void> borrar() async => _datos = {};
}

/// Sobre `shared_preferences`: no cifrado a propósito, porque no hay nada
/// sensible que cifrar.
class AlmacenObservacionShared implements AlmacenObservacion {
  AlmacenObservacionShared({this._obtener = SharedPreferences.getInstance});

  final Future<SharedPreferences> Function() _obtener;

  @override
  Future<Map<String, String>> leer() async {
    try {
      final texto = (await _obtener()).getString(claveObservacion);
      if (texto == null) return {};
      final json = jsonDecode(texto) as Map<String, dynamic>;
      return {for (final e in json.entries) e.key: '${e.value}'};
    } on Object {
      return {};
    }
  }

  @override
  Future<void> anotar(Map<String, String> valores, DateTime ahora) async {
    final todo = {
      ...await leer(),
      ...valores,
      'fecha': ahora.toUtc().toIso8601String(),
      'version': versionDeLaApp,
    };
    await (await _obtener()).setString(claveObservacion, jsonEncode(todo));
  }

  @override
  Future<void> borrar() async {
    await (await _obtener()).remove(claveObservacion);
  }
}

final almacenObservacionProvider = Provider<AlmacenObservacion>(
  (ref) => AlmacenObservacionEnMemoria(),
);
