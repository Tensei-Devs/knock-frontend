import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Título y cuerpo de un aviso: salen de los ARB por evento, nunca de la carga
/// (spec 024, R-02 y R-03).
({String titulo, String cuerpo}) textoDeAviso(
  AppLocalizations t,
  EventoAviso evento,
) => switch (evento) {
  EventoAviso.solicitudNueva => (
    titulo: t.avisoSolicitudNuevaTitulo,
    cuerpo: t.avisoSolicitudNuevaCuerpo,
  ),
  EventoAviso.solicitudSinTecnicos => (
    titulo: t.avisoSolicitudSinTecnicosTitulo,
    cuerpo: t.avisoSolicitudSinTecnicosCuerpo,
  ),
  EventoAviso.cotizacionNueva => (
    titulo: t.avisoCotizacionNuevaTitulo,
    cuerpo: t.avisoCotizacionNuevaCuerpo,
  ),
  EventoAviso.cotizacionAceptada => (
    titulo: t.avisoCotizacionAceptadaTitulo,
    cuerpo: t.avisoCotizacionAceptadaCuerpo,
  ),
  EventoAviso.cotizacionVencida => (
    titulo: t.avisoCotizacionVencidaTitulo,
    cuerpo: t.avisoCotizacionVencidaCuerpo,
  ),
  EventoAviso.mensajeNuevo => (
    titulo: t.avisoMensajeNuevoTitulo,
    cuerpo: t.avisoMensajeNuevoCuerpo,
  ),
  EventoAviso.recuperacionSolicitada => (
    titulo: t.avisoRecuperacionSolicitadaTitulo,
    cuerpo: t.avisoRecuperacionSolicitadaCuerpo,
  ),
  EventoAviso.opinionNueva => (
    titulo: t.avisoOpinionNuevaTitulo,
    cuerpo: t.avisoOpinionNuevaCuerpo,
  ),
  EventoAviso.visitaBloqueada => (
    titulo: t.avisoVisitaBloqueadaTitulo,
    cuerpo: t.avisoVisitaBloqueadaCuerpo,
  ),
};
