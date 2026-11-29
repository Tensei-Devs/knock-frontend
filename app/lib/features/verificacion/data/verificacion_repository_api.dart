import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/enviar_json.dart';
import 'package:app/features/verificacion/data/verificacion_mapper.dart';
import 'package:app/features/verificacion/domain/consentimiento.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/verificacion.dart';
import 'package:http/http.dart' as http;

/// REAL: las cuatro rutas de backend 025, escritas a mano por ADR-007. No se
/// registra ni se guarda nada y ningún error lleva el cuerpo.
class VerificacionRepositoryApi implements VerificacionRepository {
  const VerificacionRepositoryApi({
    required this.transporte,
    required this.url,
  });

  final http.Client transporte;
  final String url;

  static const _codigos = {
    'verification_under_review': MotivoDeVerificacion.enRevision,
    'curp_duplicate': MotivoDeVerificacion.curpDuplicada,
    'curp_invalid': MotivoDeVerificacion.curpInvalida,
    'already_verified': MotivoDeVerificacion.yaVerificada,
    'already_fully_verified': MotivoDeVerificacion.yaCompleta,
    'deletion_scheduled': MotivoDeVerificacion.eliminacionProgramada,
    'capture_expired': MotivoDeVerificacion.capturaVencida,
    'content_invalid': MotivoDeVerificacion.fotoNoValida,
    'photos_missing': MotivoDeVerificacion.faltanFotos,
    'photo_not_uploaded': MotivoDeVerificacion.fotoNoSubida,
    'photo_already_confirmed': MotivoDeVerificacion.fotoYaConfirmada,
  };

  /// Estados cuyo motivo hay que leer. Los 5xx incluyen el 503
  /// `verification_storage_unavailable` (almacenamiento sin desplegar).
  static const _conMotivo = {404, 409, 422, 500, 502, 503, 504};

  @override
  Future<Verificacion> miEstado() async {
    final r = await enviarJson(transporte, url, 'GET', 'me/verificacion');
    return verificacionDelContrato(r.json);
  }

  @override
  Future<CapturaCreada> crear(
    NivelDeVerificacion nivel,
    Consentimiento consentimiento,
    Curp curp,
  ) async {
    if (!consentimiento.aceptaBiometria) throw const AvisoNoAceptadoFailure();
    final r = await _escribir(
      'me/verificacion',
      cuerpo: {
        'nivel': nivel.codigo,
        'aceptaBiometria': true,
        'versionAviso': consentimiento.versionAviso,
        'curp': curp.valor,
      },
    );
    return capturaDelContrato(r.json, nivel);
  }

  @override
  Future<void> confirmarFoto(String verificacionId, TipoDeFoto tipo) =>
      _escribir(
        'me/verificacion/${Uri.encodeComponent(verificacionId)}'
        '/fotos/${tipo.codigo}/confirmar',
      );

  @override
  Future<void> enviar(String verificacionId) => _escribir(
    'me/verificacion/${Uri.encodeComponent(verificacionId)}/enviar',
  );

  Future<RespuestaJson> _escribir(String ruta, {Object? cuerpo}) async {
    final r = await enviarJson(
      transporte,
      url,
      'POST',
      ruta,
      cuerpo: cuerpo,
      aceptar: _conMotivo,
    );
    if (_conMotivo.contains(r.estado)) throw _falla(r);
    return r;
  }

  Failure _falla(RespuestaJson r) {
    if (r.estado >= 500) {
      return const VerificacionRechazadaFailure(MotivoDeVerificacion.servidor);
    }
    if (r.estado == 404) return const NoEncontradoFailure();
    final cuerpo = r.json;
    final codigo = cuerpo is Map<Object?, Object?> ? cuerpo['code'] : null;
    if (codigo == 'consent_required') return const AvisoNoAceptadoFailure();
    final motivo = _codigos[codigo];
    if (motivo != null) return VerificacionRechazadaFailure(motivo);
    return r.estado == 409
        ? const ConflictoFailure()
        : const DatosRechazadosFailure();
  }
}
