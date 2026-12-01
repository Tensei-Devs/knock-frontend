import 'dart:io';
import 'dart:typed_data';

import 'package:app/features/verificacion/data/preparar_foto.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/revision_foto.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

/// Abre la cámara y devuelve la ruta de la copia temporal, o `null` si la
/// persona canceló.
typedef CamaraDelSistema = Future<String?> Function(TipoDeFoto tipo);

typedef PrepararFoto = Future<ResultadoDeCaptura> Function(
  Uint8List bytes,
  TipoDeFoto tipo,
);

/// La cámara del sistema, **nunca la galería** (R-03 y D-05): la app no declara
/// el permiso `CAMERA` y no pide los metadatos de la foto.
Future<String?> camaraDelTelefono(TipoDeFoto tipo) async {
  final foto = await ImagePicker().pickImage(
    source: ImageSource.camera,
    preferredCameraDevice: tipo.esIne ? CameraDevice.rear : CameraDevice.front,
    requestFullMetadata: false,
  );
  return foto?.path;
}

/// Lee a memoria la copia temporal de la cámara y la borra enseguida, sirva o
/// no la foto (R-05, R-06 y R-17). No guarda ni registra nada.
class FotoLocalRepository implements FotosDeVerificacion {
  FotoLocalRepository({
    this.camara = camaraDelTelefono,
    this.preparar = prepararFotoDeVerificacionAparte,
  });

  final CamaraDelSistema camara;
  final PrepararFoto preparar;
  final _temporales = <String>{};

  @override
  Future<ResultadoDeCaptura> tomar(TipoDeFoto tipo) async {
    final String? ruta;
    try {
      ruta = await camara(tipo);
    } on PlatformException {
      return const SinCamara();
    }
    if (ruta == null) return const CapturaCancelada();
    _temporales.add(ruta);
    try {
      final archivo = File(ruta);
      // El tamaño se mira antes de leer el archivo a memoria.
      if (await archivo.length() > maximoBytesDeFoto) {
        return const FotoNoAceptada(CodigoDeRevision.ilegible);
      }
      final bytes = await archivo.readAsBytes();
      await _borrar(ruta);
      return await preparar(bytes, tipo);
    } on FileSystemException {
      return const FotoNoAceptada(CodigoDeRevision.ilegible);
    } finally {
      await _borrar(ruta);
    }
  }

  @override
  Future<void> borrarTodas() async {
    for (final ruta in [..._temporales]) {
      await _borrar(ruta);
    }
  }

  /// Si no se puede borrar, la ruta queda para el siguiente intento.
  Future<void> _borrar(String ruta) async {
    try {
      final archivo = File(ruta);
      if (archivo.existsSync()) await archivo.delete();
      _temporales.remove(ruta);
    } on FileSystemException {
      return;
    }
  }
}
