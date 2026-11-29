// Spec 051, CA-11 y CA-13: la sugerencia de oficio no deja la foto, el texto
// ni las sugerencias en disco, registros o borrador, y la foto solo sale por
// la subida privada de la spec 015. Solo datos ficticios.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _fuentes = [
  File('lib/features/actividad/domain/sugerencia_oficio.dart'),
  File('lib/features/actividad/data/sugerencia_oficio_api.dart'),
  File('lib/features/maqueta/sugerir_oficio_real.dart'),
  File('lib/core/config/sugerencia_oficio.dart'),
];

void main() {
  test('CA_051_11 no escribe en disco, registros ni borrador', () {
    final prohibido = RegExp(
      r'shared_preferences|flutter_secure_storage|path_provider|dart:io|'
      r'dart:developer|debugPrint|print\(|configureLogging|Logger\(|'
      r'borrador',
    );
    for (final archivo in _fuentes) {
      expect(
        prohibido.hasMatch(archivo.readAsStringSync()),
        isFalse,
        reason: archivo.path,
      );
    }
  });

  test('CA_051_13 la foto solo sale por la subida privada y no hay '
      'dependencia de análisis de imágenes', () {
    // La única ruta que llama la sugerencia es la del servidor; la foto la
    // sube `subir`, que en el formulario es la subida de la spec 015.
    final api = File('lib/features/actividad/data/sugerencia_oficio_api.dart')
        .readAsStringSync();
    final rutas = RegExp(r"'([a-z/-]+)'").allMatches(api).map((m) => m[1]);
    expect(rutas.where((r) => r!.contains('/')), [
      'asistente/sugerencia-oficio',
    ]);
    expect(api.contains('http://'), isFalse);
    expect(api.contains('https://'), isFalse);

    final dependencias = File('pubspec.yaml').readAsStringSync().toLowerCase();
    for (final paquete in [
      'mlkit',
      'tflite',
      'vision',
      'azure',
      'tensorflow',
    ]) {
      expect(dependencias.contains(paquete), isFalse, reason: paquete);
    }
  });
}
