import 'package:app/features/actividad/domain/solicitud.dart';

/// Si el servicio ya terminó (spec 020, CA-01): todo lo demás, incluido un
/// estado desconocido, sigue en curso.
bool esActividadTerminada(EstadoSolicitud estado) => switch (estado) {
  EstadoSolicitud.terminada ||
  EstadoSolicitud.calificada ||
  EstadoSolicitud.cancelada ||
  EstadoSolicitud.vencida => true,
  EstadoSolicitud.enviada ||
  EstadoSolicitud.cotizando ||
  EstadoSolicitud.citaConfirmada ||
  EstadoSolicitud.desconocido => false,
};

/// Separa lo que sigue en curso de lo terminado sin reordenar: el orden, de la
/// más reciente a la más antigua, lo da el servidor (spec 020, R-01).
({List<T> enCurso, List<T> terminados}) agruparActividad<T>(
  Iterable<T> recibidos,
  bool Function(T) terminado,
) => (
  enCurso: [
    for (final x in recibidos)
      if (!terminado(x)) x,
  ],
  terminados: [
    for (final x in recibidos)
      if (terminado(x)) x,
  ],
);
