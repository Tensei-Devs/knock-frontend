/// Error tipado de la app (constitución: los errores de la API y de los datos
/// llegan a la interfaz como `Failure`, nunca como excepciones crudas).
///
/// No lleva mensajes técnicos, URLs ni datos: la pantalla decide el texto que
/// ve la persona. TT-MOB-03 lo amplía con los ProblemDetails de la API.
sealed class Failure implements Exception {
  const Failure();

  @override
  String toString() => runtimeType.toString();
}

/// Los datos recibidos no cumplen el contrato (campo ausente, vacío o de otro
/// tipo).
final class DatosInvalidosFailure extends Failure {
  const DatosInvalidosFailure();
}

/// No se pudo obtener la información (sin conexión o servicio no disponible).
///
/// [sinConexion] es verdadero cuando la petición no llegó al servidor (sin
/// señal, tiempo agotado, TLS) y falso cuando el servidor respondió con un
/// error 5xx: la pantalla de la zona los dice con textos distintos (spec 017,
/// CA-10).
final class ServicioNoDisponibleFailure extends Failure {
  const ServicioNoDisponibleFailure({
    this.respuestaServidor = false,
    this.sinConexion = false,
  });

  final bool respuestaServidor;
  final bool sinConexion;
}

/// La app se compiló sin `--dart-define=KNOCK_API_URL=...` (spec 006).
final class ApiNoConfiguradaFailure extends Failure {
  const ApiNoConfiguradaFailure();
}

/// La API rechazó la credencial (401).
final class NoAutorizadoFailure extends Failure {
  const NoAutorizadoFailure();
}

/// La cuenta está suspendida (403 con `code = account_suspended`).
final class CuentaSuspendidaFailure extends Failure {
  const CuentaSuspendidaFailure();
}

/// La API negó el acceso por otro motivo (403).
final class AccesoDenegadoFailure extends Failure {
  const AccesoDenegadoFailure();
}

/// Conflicto con otra cuenta o con el estado actual (409).
final class ConflictoFailure extends Failure {
  const ConflictoFailure();
}

/// La API rechazó los datos enviados (400, 413 o 422).
final class DatosRechazadosFailure extends Failure {
  const DatosRechazadosFailure();
}

/// Demasiados intentos en poco tiempo (429).
///
/// [espera] es el tiempo que la API pidió con `Retry-After` (spec 009, R-09);
/// `null` si el error no viene de una respuesta con esa cabecera. [codigo] es el
/// `code` del ProblemDetails cuando se conoce (por ejemplo
/// `ai_daily_limit_reached`, backend 052).
final class DemasiadosIntentosFailure extends Failure {
  const DemasiadosIntentosFailure({this.espera, this.codigo});

  final Duration? espera;
  final String? codigo;
}

/// La persona no aceptó el aviso de privacidad: no se llama al servidor
/// (spec 009, R-08).
final class AvisoNoAceptadoFailure extends Failure {
  const AvisoNoAceptadoFailure();
}

/// El código del SMS no es el correcto (Firebase `invalid-verification-code`).
final class CodigoIncorrectoFailure extends Failure {
  const CodigoIncorrectoFailure();
}

/// El código del SMS ya venció; hay que pedir otro.
final class CodigoVencidoFailure extends Failure {
  const CodigoVencidoFailure();
}

/// Firebase rechazó el número de celular (`invalid-phone-number`).
final class CelularRechazadoFailure extends Failure {
  const CelularRechazadoFailure();
}

/// La verificación por SMS no está disponible: falta la configuración de
/// Firebase (`google-services.json`) en esta compilación.
final class VerificacionNoDisponibleFailure extends Failure {
  const VerificacionNoDisponibleFailure();
}

/// El recurso no existe o es de otra persona (404). La app no distingue los
/// dos casos (spec 015, CA-13).
final class NoEncontradoFailure extends Failure {
  const NoEncontradoFailure();
}

/// `code` del 429 cuando se alcanzó el límite de textos que la moderación
/// revisa en poco tiempo (va en [DemasiadosIntentosFailure.codigo]).
const codigoLimiteDeModeracion = 'moderation_limit';

/// La moderación rechazó el texto (422 `content_rejected`, spec 015 CA-22).
///
/// [alGuardar] es `true` cuando se rechazó al guardar un texto del perfil (el
/// nombre de la cuenta, el perfil de técnico o un servicio) y no al enviar.
final class ContenidoRechazadoFailure extends Failure {
  const ContenidoRechazadoFailure({this.alGuardar = false});

  final bool alGuardar;
}

/// La moderación no respondió (503 `moderation_unavailable`, spec 015 CA-22).
/// [alGuardar] como en [ContenidoRechazadoFailure].
final class ModeracionNoDisponibleFailure extends Failure {
  const ModeracionNoDisponibleFailure({this.alGuardar = false});

  final bool alGuardar;
}

/// El oficio o la colonia ya no existen (422 `trade_invalid` o
/// `colonia_not_found`, spec 015 §7).
final class OpcionNoDisponibleFailure extends Failure {
  const OpcionNoDisponibleFailure();
}

/// Una foto no se puede usar: no es JPEG ni PNG, pesa más de 5 MB, es enorme
/// o no se puede leer (spec 015, CA-18).
final class FotoNoValidaFailure extends Failure {
  const FotoNoValidaFailure();
}

/// Por qué el servidor rechazó una elección de cotización (409, spec 015
/// CA-12, códigos de backend 021 en inglés).
enum MotivoEleccionRechazada {
  /// `request_already_chosen`.
  yaElegida,

  /// `quote_unavailable`.
  cotizacionNoDisponible,

  /// `request_expired`.
  vencida,

  /// `request_cancelled`.
  cancelada,

  /// `request_without_quotes`.
  sinCotizaciones,
}

/// El servidor rechazó la elección por el estado de la solicitud o de la
/// cotización (409). No se crea cita y la app no reintenta sola (CA-12).
final class EleccionRechazadaFailure extends Failure {
  const EleccionRechazadaFailure(this.motivo);

  final MotivoEleccionRechazada motivo;
}

/// La visita ya no permite avisos de confianza (409 `visit_not_notifiable`,
/// spec 022 CA-16). Es el único 409 que bloquea el aviso; otro conflicto deja
/// enviar el texto de respaldo.
final class AvisoNoPermitidoFailure extends Failure {
  const AvisoNoPermitidoFailure();
}

/// La visita no admite opinión: ya se calificó o venció el plazo de 30 días
/// (409 `review_not_allowed`, spec 041 CA-08).
final class OpinionNoPermitidaFailure extends Failure {
  const OpinionNoPermitidaFailure();
}

/// La persona ya estaba bloqueada (409 `already_blocked`, spec 033 CA-03).
final class YaBloqueadoFailure extends Failure {
  const YaBloqueadoFailure();
}

/// El reporte no se puede apelar: sin decisión o ya apelado (409
/// `appeal_not_allowed`, spec 033 CA-18).
final class ApelacionNoPermitidaFailure extends Failure {
  const ApelacionNoPermitidaFailure();
}

/// La opinión ya tiene respuesta (409 `review_already_answered`, spec 041
/// CA-11).
final class OpinionYaRespondidaFailure extends Failure {
  const OpinionYaRespondidaFailure();
}

/// La persona no tiene perfil de técnico (403 `not_a_technician`, spec 046
/// CA-07).
final class SinPerfilTecnicoFailure extends Failure {
  const SinPerfilTecnicoFailure();
}

/// Por qué el servidor ya no admite la cotización (409, spec 046 CA-05).
enum MotivoCotizacionRechazada {
  /// `request_not_quotable`.
  yaNoSeCotiza,

  /// `quote_duplicate`.
  yaCotizada,

  /// `quote_quota_full`.
  cupoLleno,
}

final class CotizacionNoPermitidaFailure extends Failure {
  const CotizacionNoPermitidaFailure(this.motivo);

  final MotivoCotizacionRechazada motivo;
}

/// El servidor no tiene configurado el recurso de IA (503 en
/// `/api/v1/asistente/*`, spec 042 D-04).
final class AsistenteNoDisponibleFailure extends Failure {
  const AsistenteNoDisponibleFailure();
}

/// Por qué el servidor (o el almacenamiento) no dejó seguir con la
/// verificación de identidad (spec 018, §4).
enum MotivoDeVerificacion {
  /// `verification_under_review`.
  enRevision,

  /// `curp_duplicate`.
  curpDuplicada,

  /// `curp_invalid`.
  curpInvalida,

  /// `already_verified`.
  yaVerificada,

  /// `already_fully_verified`.
  yaCompleta,

  /// `deletion_scheduled`.
  eliminacionProgramada,

  /// `capture_expired`, o el enlace de subida vencido o rechazado.
  capturaVencida,

  /// `content_invalid`.
  fotoNoValida,

  /// `photos_missing`.
  faltanFotos,

  /// `photo_not_uploaded`.
  fotoNoSubida,

  /// `photo_already_confirmed`.
  fotoYaConfirmada,

  /// Cualquier 5xx, incluido `verification_storage_unavailable`.
  servidor,
}

/// La verificación de identidad no pudo seguir (spec 018).
final class VerificacionRechazadaFailure extends Failure {
  const VerificacionRechazadaFailure(this.motivo);

  final MotivoDeVerificacion motivo;
}
