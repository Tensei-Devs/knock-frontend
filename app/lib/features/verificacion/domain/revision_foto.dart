/// Revisión de calidad en el teléfono (spec 018, R-04 y CA-03).
///
/// Los umbrales son la «propuesta por defecto» de la spec (§13), valores
/// iniciales **sin calibrar con teléfonos reales**. El servidor es el juez
/// final.
library;

/// Por qué una foto no sirve.
enum CodigoDeRevision {
  vertical,
  muyPequena,
  muyOscura,
  reflejo,
  borrosa,
  ilegible,
}

/// Lo que se mide de una foto ya orientada. El brillo y la nitidez se miden en
/// escala de grises (0 a 255).
final class MedidasDeFoto {
  const MedidasDeFoto({
    required this.ancho,
    required this.alto,
    required this.brilloMedio,
    required this.fraccionSaturada,
    required this.varianzaLaplaciana,
  });

  final int ancho;
  final int alto;
  final double brilloMedio;

  /// Parte de los píxeles (0 a 1) casi blancos.
  final double fraccionSaturada;
  final double varianzaLaplaciana;
}

final class RevisionFoto {
  const RevisionFoto._(this.codigo);

  static const int ladoMayorMinimo = 640;
  static const int ladoMenorMinimo = 480;
  static const double brilloMinimo = 40;
  static const double brilloMaximo = 220;
  static const double maximaFraccionSaturada = 0.05;
  static const double varianzaMinima = 100;

  /// `null` si la foto sirve.
  final CodigoDeRevision? codigo;

  bool get valida => codigo == null;

  /// [esIne] exige que la foto no esté en vertical (por la proporción del
  /// recuadro, no por la orientación EXIF).
  static RevisionFoto evaluar(MedidasDeFoto m, {required bool esIne}) =>
      RevisionFoto._(_forma(m, esIne: esIne) ?? _luz(m) ?? _nitidez(m));

  static CodigoDeRevision? _forma(MedidasDeFoto m, {required bool esIne}) {
    final mayor = m.ancho > m.alto ? m.ancho : m.alto;
    final menor = m.ancho > m.alto ? m.alto : m.ancho;
    if (mayor < ladoMayorMinimo || menor < ladoMenorMinimo) {
      return CodigoDeRevision.muyPequena;
    }
    return esIne && m.alto > m.ancho ? CodigoDeRevision.vertical : null;
  }

  static CodigoDeRevision? _luz(MedidasDeFoto m) {
    if (m.brilloMedio < brilloMinimo) return CodigoDeRevision.muyOscura;
    final quemada =
        m.brilloMedio > brilloMaximo ||
        m.fraccionSaturada > maximaFraccionSaturada;
    return quemada ? CodigoDeRevision.reflejo : null;
  }

  static CodigoDeRevision? _nitidez(MedidasDeFoto m) =>
      m.varianzaLaplaciana < varianzaMinima ? CodigoDeRevision.borrosa : null;
}
