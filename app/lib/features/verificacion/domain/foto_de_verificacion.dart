/// Las fotos de la verificación (spec 018). Todo vive en memoria.
library;

import 'dart:typed_data';

import 'package:app/features/verificacion/domain/revision_foto.dart';

/// Los valores de `tipo` de backend 025 (R-10).
enum TipoDeFoto {
  ineFrente('ine_frente'),
  ineReverso('ine_reverso'),
  selfie('selfie');

  const TipoDeFoto(this.codigo);

  final String codigo;

  bool get esIne => this != TipoDeFoto.selfie;
}

/// Una foto lista para subir: JPEG sin metadatos.
final class FotoDeVerificacion {
  const FotoDeVerificacion({required this.tipo, required this.bytes});

  final TipoDeFoto tipo;
  final Uint8List bytes;

  @override
  String toString() => 'FotoDeVerificacion(${tipo.codigo})';
}

/// Lo que pasó al pedir una foto a la cámara.
sealed class ResultadoDeCaptura {
  const ResultadoDeCaptura();
}

final class FotoTomada extends ResultadoDeCaptura {
  const FotoTomada(this.foto);

  final FotoDeVerificacion foto;
}

final class FotoNoAceptada extends ResultadoDeCaptura {
  const FotoNoAceptada(this.codigo);

  final CodigoDeRevision codigo;
}

/// La persona cerró la cámara sin tomar nada.
final class CapturaCancelada extends ResultadoDeCaptura {
  const CapturaCancelada();
}

/// El teléfono no tiene cámara o no se pudo abrir.
final class SinCamara extends ResultadoDeCaptura {
  const SinCamara();
}

/// La cámara del teléfono: nunca la galería (R-03). Quien la implemente borra
/// la copia temporal (R-06).
abstract interface class FotosDeVerificacion {
  Future<ResultadoDeCaptura> tomar(TipoDeFoto tipo);

  /// Borra cualquier copia temporal que quede en el teléfono.
  Future<void> borrarTodas();
}
