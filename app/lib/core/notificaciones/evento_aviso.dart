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
  mensajeNuevo('mensaje_nuevo', TipoAviso.mensajes),

  /// Opinión nueva sobre el técnico (spec 034, AVI-A1); la rige la preferencia
  /// de visitas (AVI-A2).
  opinionNueva('opinion_nueva', TipoAviso.visitas),

  /// Alguien pidió recuperar el acceso a la cuenta (spec 029, SEL-A3): abre
  /// los avisos, donde está «No fui yo».
  recuperacionSolicitada('recuperacion_solicitada', TipoAviso.seguridad),

  /// El código de llegada se capturó mal tres veces y la visita quedó
  /// bloqueada (HU-038, CA3). Le llega al cliente y abre su visita.
  visitaBloqueada('visita_bloqueada', TipoAviso.seguridad);

  const EventoAviso(this.contrato, this.tipo);

  /// Nombre en la carga.
  final String contrato;

  /// Preferencia que lo filtra.
  final TipoAviso tipo;

  /// Pantalla que abre. [recurso] ya viene validado; la plantilla es de una
  /// lista cerrada y nunca de un texto recibido.
  ///
  /// La visita del técnico no tiene pantalla propia todavía: abre Trabajo.
  ///
  /// Con [maqueta] abre las pantallas de la maqueta, que es la interfaz de la
  /// app (spec 045, REAL-06); la opinión nueva lleva a la reputación del
  /// técnico (spec 034, AVI-A1).
  String ruta(String recurso, {bool maqueta = false}) => switch (this) {
    solicitudNueva || cotizacionAceptada || cotizacionVencida => Rutas.trabajo,
    solicitudSinTecnicos =>
      maqueta ? Rutas.maquetaEnviada(recurso) : Rutas.solicitud(recurso),
    cotizacionNueva =>
      maqueta ? Rutas.maquetaComparar(recurso) : Rutas.cotizaciones(recurso),
    mensajeNuevo => Rutas.conversacion(recurso),
    opinionNueva => maqueta ? Rutas.maquetaReputacion : Rutas.trabajo,
    recuperacionSolicitada => maqueta ? Rutas.maquetaAvisos : Rutas.cuenta,
    visitaBloqueada => Rutas.visita(recurso),
  };
}
