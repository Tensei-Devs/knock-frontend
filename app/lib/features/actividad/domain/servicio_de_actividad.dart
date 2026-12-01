import 'package:app/features/actividad/domain/solicitud.dart';

/// La acción principal de la tarjeta de un servicio (spec 020, §7).
enum AccionPrincipal { verYElegir, verVisita, verDetalle, pedirDeNuevo }

/// La acción depende solo del estado (spec 020, R-02). Sin cotizaciones no hay
/// qué elegir y sin visita no hay qué ver: queda el detalle, igual que con un
/// estado desconocido.
AccionPrincipal accionPrincipalDe(
  EstadoSolicitud estado, {
  required int totalCotizaciones,
  required bool tieneVisita,
}) => switch (estado) {
  EstadoSolicitud.cotizando when totalCotizaciones > 0 =>
    AccionPrincipal.verYElegir,
  EstadoSolicitud.citaConfirmada when tieneVisita => AccionPrincipal.verVisita,
  EstadoSolicitud.cancelada ||
  EstadoSolicitud.vencida => AccionPrincipal.pedirDeNuevo,
  _ => AccionPrincipal.verDetalle,
};
