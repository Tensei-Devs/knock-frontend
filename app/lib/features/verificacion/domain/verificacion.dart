/// El estado de mi verificación de identidad (spec 018; backend 025).
library;

import 'package:app/features/verificacion/domain/consentimiento.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';

enum EstadoDeVerificacion {
  sinVerificar,
  enCaptura,
  enRevision,
  verificada,
  noVerificada,
}

/// `pendiente`, `cifrada` o `borrada` (spec 018, R-19).
enum EstadoDeFoto { pendiente, cifrada, borrada }

/// Lo único que ve quien consulta a un técnico (R-08 y CA-13).
enum VistaPublicaDeVerificacion { verificado, sinVerificar }

/// `GET /me/verificacion`, solo con lo que la app usa. Las fotos y la CURP no
/// llegan ni se guardan.
final class Verificacion {
  const Verificacion({
    required this.estado,
    this.motivo,
    this.consejos = const [],
    this.nivel,
    this.nivelOtorgado,
    this.fotos = const {},
    this.enviadoEn,
    this.puedeReintentar = false,
  });

  final EstadoDeVerificacion estado;

  /// Texto del catálogo del servidor, o `fotos_borradas`.
  final String? motivo;
  final List<String> consejos;

  /// El nivel que se pidió.
  final NivelDeVerificacion? nivel;

  /// `basica` o `completa`.
  final String? nivelOtorgado;
  final Map<TipoDeFoto, EstadoDeFoto> fotos;
  final DateTime? enviadoEn;
  final bool puedeReintentar;

  bool get fotosBorradas => motivo == 'fotos_borradas';

  /// Sin motivo, consejos ni fotos.
  VistaPublicaDeVerificacion get vistaPublica =>
      estado == EstadoDeVerificacion.verificada
      ? VistaPublicaDeVerificacion.verificado
      : VistaPublicaDeVerificacion.sinVerificar;

  /// El nivel que se puede enviar ahora, o `null` si no toca enviar nada
  /// (R-10; el servidor decide con `puedeReintentar`).
  NivelDeVerificacion? get nivelPorEnviar {
    if (!puedeReintentar || estado == EstadoDeVerificacion.enRevision) {
      return null;
    }
    if (estado == EstadoDeVerificacion.verificada) {
      return nivelOtorgado == NivelDeVerificacion.basica.codigo
          ? NivelDeVerificacion.completa
          : null;
    }
    return nivel ?? NivelDeVerificacion.basica;
  }
}

abstract interface class VerificacionRepository {
  /// Falla con un `Failure`.
  Future<Verificacion> miEstado();

  /// Crea la verificación. Sin consentimiento falla sin llamar a la API
  /// (CA-17). No se reintenta solo (R-16).
  Future<CapturaCreada> crear(
    NivelDeVerificacion nivel,
    Consentimiento consentimiento,
    Curp curp,
  );

  Future<void> confirmarFoto(String verificacionId, TipoDeFoto tipo);

  /// Manda a revisión.
  Future<void> enviar(String verificacionId);
}
