import 'package:app/core/errores/failure.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/revision_foto.dart';

/// `cerrado`: el servidor dijo que no toca enviar (por ejemplo, ya hay una en
/// revisión).
enum PasoDeEnvio { consentimiento, captura, revision, enviada, cerrado }

/// Lo que dibuja el envío. No incluye la CURP, el identificador ni los enlaces.
final class EstadoDeEnvio {
  const EstadoDeEnvio({
    this.paso = PasoDeEnvio.consentimiento,
    this.nivel = NivelDeVerificacion.basica,
    this.fotos = const {},
    this.confirmadas = const {},
    this.actual,
    this.rechazo,
    this.sinCamara = false,
    this.tomando = false,
    this.enviando = false,
    this.subiendo = 0,
    this.error,
  });

  final PasoDeEnvio paso;
  final NivelDeVerificacion nivel;
  final Map<TipoDeFoto, FotoDeVerificacion> fotos;

  /// Las que el servidor ya cifró: no se pueden repetir.
  final Set<TipoDeFoto> confirmadas;

  /// La foto que se está pidiendo en el paso de captura.
  final TipoDeFoto? actual;
  final CodigoDeRevision? rechazo;
  final bool sinCamara;
  final bool tomando;
  final bool enviando;

  /// Número (desde 1) de la foto que se está subiendo.
  final int subiendo;
  final Failure? error;
}
