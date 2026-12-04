import 'package:app/core/errores/failure.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Texto que ve la persona para un error (spec 002, R-03 y CA-02).
///
/// Sale de los ARB, así que sigue el idioma activo (en español para quien usa
/// la app en español). Nunca incluye el cuerpo de la respuesta, URLs ni
/// `toString()` del error: un fallo que no es [Failure] cae en el mensaje
/// genérico.
String mensajeDeError(AppLocalizations textos, Object error) {
  if (error is! Failure) return textos.errorInesperado;
  return switch (error) {
    ServicioNoDisponibleFailure() => textos.errorSinConexion,
    NoAutorizadoFailure() => textos.errorSesionVencida,
    CuentaSuspendidaFailure() => textos.errorCuentaSuspendida,
    AccesoDenegadoFailure() => textos.errorAccesoDenegado,
    ConflictoFailure() => textos.errorConflicto,
    DatosRechazadosFailure() => textos.errorDatosRechazados,
    DemasiadosIntentosFailure(codigo: codigoLimiteDeModeracion) =>
      textos.moderacionLimite,
    DemasiadosIntentosFailure() => textos.errorDemasiadosIntentos,
    DatosInvalidosFailure() => textos.errorDatosInvalidos,
    ApiNoConfiguradaFailure() => textos.errorApiNoConfigurada,
    // Sin texto propio hasta que KNOCK-228 traiga la pantalla del aviso.
    AvisoNoAceptadoFailure() => textos.errorDatosRechazados,
    CodigoIncorrectoFailure() => textos.errorCodigoIncorrecto,
    CodigoVencidoFailure() => textos.errorCodigoVencido,
    CelularRechazadoFailure() => textos.errorCelularRechazado,
    VerificacionNoDisponibleFailure() => textos.errorVerificacionNoDisponible,
    NoEncontradoFailure() => textos.solicitudNoDisponible,
    ContenidoRechazadoFailure(alGuardar: true) =>
      textos.moderacionRechazadoAlGuardar,
    ContenidoRechazadoFailure() => textos.solicitudErrorContenidoRechazado,
    ModeracionNoDisponibleFailure(alGuardar: true) =>
      textos.moderacionNoDisponibleAlGuardar,
    ModeracionNoDisponibleFailure() => textos.solicitudErrorModeracion,
    OpcionNoDisponibleFailure() => textos.solicitudErrorOpcionNoDisponible,
    FotoNoValidaFailure() => textos.solicitudFotoNoValida,
    AvisoNoPermitidoFailure() => textos.avisoNoPermitido,
    OpinionNoPermitidaFailure() => textos.opinionesErrorNoPermitida,
    OpinionYaRespondidaFailure() => textos.opinionesErrorYaRespondida,
    YaBloqueadoFailure() => textos.bloqueosErrorYaBloqueado,
    ApelacionNoPermitidaFailure() => textos.bloqueosErrorApelacion,
    SinPerfilTecnicoFailure() => textos.cotizarSinPerfil,
    CotizacionNoPermitidaFailure(:final motivo) => switch (motivo) {
      MotivoCotizacionRechazada.yaNoSeCotiza => textos.cotizarYaNoSeCotiza,
      MotivoCotizacionRechazada.yaCotizada => textos.cotizarYaCotizada,
      MotivoCotizacionRechazada.cupoLleno => textos.cotizarCupoLleno,
    },
    AsistenteNoDisponibleFailure() => textos.asistenteNoDisponible,
    VerificacionRechazadaFailure(:final motivo) => _textoDeVerificacion(
      textos,
      motivo,
    ),
    EleccionRechazadaFailure(:final motivo) => switch (motivo) {
      MotivoEleccionRechazada.yaElegida => textos.cotizacionYaElegida,
      MotivoEleccionRechazada.cotizacionNoDisponible =>
        textos.cotizacionRetirada,
      MotivoEleccionRechazada.vencida => textos.cotizacionMotivoVencida,
      MotivoEleccionRechazada.cancelada => textos.cotizacionMotivoCancelada,
      MotivoEleccionRechazada.sinCotizaciones =>
        textos.cotizacionMotivoSinCotizaciones,
    },
  };
}

/// Los mensajes exactos de la spec 018 (§7).
String _textoDeVerificacion(
  AppLocalizations textos,
  MotivoDeVerificacion motivo,
) => switch (motivo) {
  MotivoDeVerificacion.enRevision => textos.verificacionErrorEnRevision,
  MotivoDeVerificacion.curpDuplicada => textos.verificacionErrorSoporte,
  MotivoDeVerificacion.curpInvalida => textos.verificacionCurpInvalida,
  MotivoDeVerificacion.yaVerificada => textos.verificacionErrorYaVerificada,
  MotivoDeVerificacion.yaCompleta => textos.verificacionErrorYaCompleta,
  MotivoDeVerificacion.eliminacionProgramada =>
    textos.verificacionErrorEliminacion,
  MotivoDeVerificacion.capturaVencida => textos.verificacionEnlaceVencido,
  MotivoDeVerificacion.fotoNoValida => textos.verificacionErrorContenido,
  MotivoDeVerificacion.faltanFotos ||
  MotivoDeVerificacion.fotoNoSubida ||
  MotivoDeVerificacion.fotoYaConfirmada => textos.verificacionErrorFaltaFoto,
  MotivoDeVerificacion.servidor => textos.verificacionErrorServidor,
};
