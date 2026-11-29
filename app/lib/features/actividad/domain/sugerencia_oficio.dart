// Sugerencia de oficio a partir de la foto de la solicitud (spec 051; backend
// 067). Nada de esto se guarda en el teléfono.

/// De dónde sale la sugerencia. Solo [azureVision] es aprendizaje
/// automático; [sinonimos] son reglas sobre la descripción.
enum FuenteDeSugerencia { azureVision, sinonimos, ninguna }

/// Un oficio sugerido: la clave del catálogo y su nombre. El `puntaje` del
/// servidor no se lee ni se muestra (CA-05).
final class OficioSugerido {
  const OficioSugerido({required this.oficioClave, required this.nombre});

  final String oficioClave;
  final String nombre;
}

/// Lo que devuelve `POST /asistente/sugerencia-oficio`, ya recortado a lo que
/// la app usa.
final class SugerenciaDeOficio {
  const SugerenciaDeOficio({required this.fuente, required this.sugerencias});

  /// Como mucho tres, en el orden recibido.
  static const maximo = 3;

  final FuenteDeSugerencia fuente;
  final List<OficioSugerido> sugerencias;

  /// Hay algo que mostrar: una fuente real con al menos un oficio. Si no, la
  /// pantalla muestra el texto neutro (CA-07) sin decir el motivo.
  bool get haySugerencia =>
      fuente != FuenteDeSugerencia.ninguna && sugerencias.isNotEmpty;
}

abstract interface class SugerenciaOficioRepository {
  /// Pide la sugerencia para la foto ya subida [archivoId]. [texto] es la
  /// descripción; solo se manda si mide de 8 a 500 caracteres. Falla con
  /// `NoEncontradoFailure` (404 `photo_not_found`), `DatosRechazadosFailure`
  /// (413 o 422) o el `Failure` común del transporte.
  Future<SugerenciaDeOficio> sugerir({
    required String archivoId,
    String? texto,
  });
}
