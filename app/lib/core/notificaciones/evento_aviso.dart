import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/core/router/rutas.dart';

/// Avisos de la cadena de solicitudes (spec 024, §4.2).
///
/// Faltan los de solicitud cancelada y vencida para el cliente y el técnico
/// que cotizó: la spec los llama `request_cancelled` y `request_expired` y el
/// backend envía `solicitud_cancelada` y `solicitud_vencida`. Hasta que la
/// enmienda decida el nombre se tratan como desconocidos (CA-08).
enum EventoAviso {
  solicitudNueva('solicitud_nueva', TipoAviso.cotizaciones),
  solicitudSinTecnicos('solicitud_sin_tecnicos', TipoAviso.cotizaciones),
  cotizacionNueva('cotizacion_nueva', TipoAviso.cotizaciones),
  cotizacionAceptada('cotizacion_aceptada', TipoAviso.visitas),
  cotizacionVencida('cotizacion_vencida', TipoAviso.cotizaciones),
  mensajeNuevo('mensaje_nuevo', TipoAviso.mensajes);

  const EventoAviso(this.contrato, this.tipo);

  /// Nombre en la carga.
  final String contrato;

  /// Preferencia que lo filtra.
  final TipoAviso tipo;

  /// Pantalla que abre. [recurso] ya viene validado; la plantilla es de una
  /// lista cerrada y nunca de un texto recibido.
  ///
  /// La visita del técnico no tiene pantalla propia todavía: abre Trabajo.
  String ruta(String recurso) => switch (this) {
    solicitudNueva || cotizacionAceptada || cotizacionVencida => Rutas.trabajo,
    solicitudSinTecnicos => Rutas.solicitud(recurso),
    cotizacionNueva => Rutas.cotizaciones(recurso),
    mensajeNuevo => Rutas.conversacion(recurso),
  };
}
