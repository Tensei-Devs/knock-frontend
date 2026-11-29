import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/contrato_json.dart';
import 'package:app/core/red/enviar_json.dart';
import 'package:app/features/actividad/domain/sugerencia_oficio.dart';
import 'package:http/http.dart' as http;

/// REAL: `POST /api/v1/asistente/sugerencia-oficio` (backend 067, §5.1). Va por
/// el transporte con sesión (spec 026). Un `POST` nunca entra en la caché de
/// respuestas. No registra la foto, el texto ni las sugerencias, y no se
/// reintenta solo (CA-09).
class SugerenciaOficioApi implements SugerenciaOficioRepository {
  const SugerenciaOficioApi({required this.transporte, required this.url});

  final http.Client transporte;
  final String url;

  @override
  Future<SugerenciaDeOficio> sugerir({
    required String archivoId,
    String? texto,
  }) async {
    final descripcion = texto?.trim() ?? '';
    final r = await enviarJson(
      transporte,
      url,
      'POST',
      'asistente/sugerencia-oficio',
      cuerpo: {
        'archivoId': archivoId,
        'consentimientoAnalisisFoto': true,
        if (descripcion.length >= 8 && descripcion.length <= 500)
          'texto': descripcion,
      },
      aceptar: const {404, 413, 422},
    );
    return switch (r.estado) {
      404 => throw const NoEncontradoFailure(),
      413 || 422 => throw const DatosRechazadosFailure(),
      _ => _sugerencia(r.json),
    };
  }

  static SugerenciaDeOficio _sugerencia(Object? json) {
    final m = objetoDelContrato(json);
    final fuente = switch (m['fuente']) {
      'azure_vision' => FuenteDeSugerencia.azureVision,
      'sinonimos' => FuenteDeSugerencia.sinonimos,
      'ninguna' => FuenteDeSugerencia.ninguna,
      _ => throw const DatosInvalidosFailure(),
    };
    final sugerido = textoObligatorio(m['estado']) == 'sugerido';
    final lista = listaDelContrato(m['sugerencias']);
    return SugerenciaDeOficio(
      fuente: sugerido ? fuente : FuenteDeSugerencia.ninguna,
      sugerencias: [
        for (final s in lista.take(SugerenciaDeOficio.maximo)) _oficio(s),
      ],
    );
  }

  static OficioSugerido _oficio(Object? json) {
    final m = objetoDelContrato(json);
    return OficioSugerido(
      oficioClave: textoObligatorio(m['oficioClave']),
      nombre: textoObligatorio(m['nombre']),
    );
  }
}
