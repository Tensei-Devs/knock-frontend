import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:flutter/foundation.dart';

final _objectId = RegExp(r'^[0-9a-f]{24}$');
final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

const _largoMaximoDeCampo = 64;
const _tamanoMaximo = 1024;

/// Identificador opaco de un recurso (`ObjectId`). No se imprime.
@immutable
class IdRecurso {
  const IdRecurso._(this.valor);

  static IdRecurso? desde(Object? valor) =>
      valor is String && _objectId.hasMatch(valor) ? IdRecurso._(valor) : null;

  final String valor;

  @override
  bool operator ==(Object other) => other is IdRecurso && other.valor == valor;

  @override
  int get hashCode => valor.hashCode;

  @override
  String toString() => 'IdRecurso';
}

/// Carga versión 1 de un aviso (spec 024, §4.1): solo identificadores opacos.
@immutable
class CargaAviso {
  const CargaAviso._({
    required this.evento,
    required this.recurso,
    required this.aviso,
    this.conversacion,
  });

  /// Lee la carga; `null` si algo no cumple §4.1. Nunca lanza. Los campos que
  /// no están en la tabla se ignoran.
  static CargaAviso? desde(Map<String, Object?> datos) {
    if (!_cabe(datos) || datos['v'] != '1') return null;
    final evento = EventoAviso.values
        .where((e) => e.contrato == datos['evento'])
        .firstOrNull;
    if (evento == null || datos['tipo'] != evento.tipo.name) return null;
    final recurso = IdRecurso.desde(datos['recurso']);
    final aviso = datos['aviso'];
    final conversacion = IdRecurso.desde(datos['conversacion']);
    if (recurso == null || aviso is! String || !_uuid.hasMatch(aviso)) {
      return null;
    }
    if (evento == EventoAviso.mensajeNuevo && conversacion == null) return null;
    return CargaAviso._(
      evento: evento,
      recurso: recurso,
      aviso: aviso,
      conversacion: conversacion,
    );
  }

  static bool _cabe(Map<String, Object?> datos) {
    var total = 0;
    for (final MapEntry(:key, :value) in datos.entries) {
      final texto = '$value';
      if (texto.length > _largoMaximoDeCampo) return false;
      total += key.length + texto.length;
    }
    return total <= _tamanoMaximo;
  }

  final EventoAviso evento;
  final IdRecurso recurso;

  /// Identificador del envío, para no mostrarlo dos veces.
  final String aviso;
  final IdRecurso? conversacion;

  /// Sin identificadores (R-12).
  @override
  String toString() => 'CargaAviso(${evento.contrato})';
}
