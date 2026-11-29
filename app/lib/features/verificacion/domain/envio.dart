/// El envío de la verificación (spec 018, §4 y §5).
library;

import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';

/// Los niveles de backend 025 (R-03) y sus fotos, en el orden de captura.
enum NivelDeVerificacion {
  basica('basica', [TipoDeFoto.ineFrente, TipoDeFoto.selfie]),
  completa('completa', [
    TipoDeFoto.ineFrente,
    TipoDeFoto.ineReverso,
    TipoDeFoto.selfie,
  ]);

  const NivelDeVerificacion(this.codigo, this.fotos);

  final String codigo;
  final List<TipoDeFoto> fotos;

  static NivelDeVerificacion? leer(String? codigo) {
    for (final nivel in values) {
      if (nivel.codigo == codigo) return nivel;
    }
    return null;
  }
}

/// El enlace firmado de una foto. No se guarda, no se registra y [toString] no
/// lo muestra.
final class Subida {
  const Subida({required this.tipo, required this.url, required this.venceEn});

  final TipoDeFoto tipo;
  final Uri url;
  final DateTime venceEn;

  @override
  String toString() => 'Subida(${tipo.codigo})';
}

/// La respuesta 201 de la creación: vive solo mientras dura el envío.
final class CapturaCreada {
  const CapturaCreada({required this.id, required this.subidas});

  final String id;
  final Map<TipoDeFoto, Subida> subidas;

  @override
  String toString() => 'CapturaCreada';
}

/// Sube una foto a su enlace firmado.
///
/// **No hay implementación real todavía** (spec 018, §13: «Hasta resolverlo no
/// se implementa la subida»): el almacenamiento exige encabezados que el
/// servidor no devuelve. Solo las pruebas la implementan.
///
/// Un enlace vencido o rechazado falla con la captura vencida (CA-06).
abstract interface class SubidaDeVerificacion {
  Future<void> subir(Subida destino, FotoDeVerificacion foto);
}
