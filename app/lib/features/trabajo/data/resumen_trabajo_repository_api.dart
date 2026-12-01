import 'dart:convert';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/red/errores_api.dart';
import 'package:app/features/trabajo/domain/resumen_de_trabajo.dart';
import 'package:knock_api/api.dart' as api;

/// Fuente del resumen privado y sus terminadas (spec 019, R-02).
class ResumenTrabajoRepositoryApi implements ResumenTrabajoRepository {
  const ResumenTrabajoRepositoryApi(this._api);

  final api.TrabajoApi? _api;

  @override
  Future<ResumenDeTrabajo> consultar({
    String? cursor,
    Future<void>? cancelar,
  }) => llamarApi(() async {
    try {
      final trabajo = _api ?? (throw const ApiNoConfiguradaFailure());
      final respuesta = await trabajo.apiVversionTecnicosMeTrabajoGet(
        versionApi,
        cursorTerminadas: cursor,
        limit: 20,
        abortTrigger: cancelar,
      );
      if (respuesta == null) throw const DatosInvalidosFailure();
      return _mapear(respuesta);
    } on api.ApiException catch (error) {
      if (error.code == 403 && _sinPerfil(error.message)) {
        throw const SinPerfilTecnicoFailure();
      }
      if (error.code >= 500 && error.innerException == null) {
        throw const ServicioNoDisponibleFailure(respuestaServidor: true);
      }
      rethrow;
    } on FormatException {
      throw const DatosInvalidosFailure();
    }
  });

  static bool _sinPerfil(String? cuerpo) {
    if (cuerpo == null) return false;
    try {
      final json = jsonDecode(cuerpo);
      return json is Map<String, Object?> && json['code'] == 'not_a_technician';
    } on FormatException {
      return false;
    }
  }

  static ResumenDeTrabajo _mapear(api.TrabajoResponse respuesta) {
    final nivel = respuesta.nivel;
    return (
      disponibleHoy: respuesta.disponibleHoy,
      verificacion: respuesta.verificacion.estado,
      nivel: nivel is Map<String, Object?> && nivel['nombre'] is String
          ? nivel['nombre'] as String
          : null,
      visitas: [
        for (final v in respuesta.proximasVisitas)
          (
            id: v.visitaId,
            solicitudId: v.solicitudId,
            dia:
                DateTime.tryParse(v.dia) ??
                (throw const DatosInvalidosFailure()),
            hora: v.hora,
            modalidad: v.modalidad,
            estado: v.estado,
            colonia: v.cliente.colonia,
            direccion:
                v.modalidad == 'domicilio' &&
                    (v.estado == 'confirmada' || v.estado == 'en_curso')
                ? v.lugar.direccion
                : null,
            precio: v.precio,
            tope: v.tope,
            puedeLlegar: v.puedeLlegar,
          ),
      ],
      cotizaciones: [
        for (final c in respuesta.cotizacionesEnviadas)
          (
            oficio: c.oficioNombre,
            tipoPrecio: c.tipoPrecio,
            precio: c.precio,
            precioMin: c.precioMin,
            precioMax: c.precioMax,
            tope: c.tope,
            estado: c.estado,
            motivoRechazo: c.motivoRechazo,
            enviadaEn: c.enviadaEn,
          ),
      ],
      terminadas: (
        items: [
          for (final t in respuesta.terminadas.items)
            (
              id: t.solicitudId,
              oficio: t.oficioNombre,
              fecha: t.terminadaEn,
              precio: t.precio,
              calificacion: _calificacion(t.calificacion),
            ),
        ],
        siguiente: respuesta.terminadas.nextCursor,
      ),
      trabajosTerminados: respuesta.resumen.trabajosTerminados,
      calificacion: _calificacion(respuesta.resumen.calificacion),
    );
  }

  static double? _calificacion(Object? valor) => switch (valor) {
    null => null,
    final num nota => nota.toDouble(),
    _ => throw const DatosInvalidosFailure(),
  };
}
