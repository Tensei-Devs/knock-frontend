// Spec 049, CA-12 (KNOCK-288): la comprobación de certificado y las señales de
// teléfono no usan App Check, no envían nada y no tocan el bloqueo local.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _leer(String ruta) => File(ruta).readAsStringSync();

void main() {
  test('CA_049_12 la comprobación de certificado no lleva X-Firebase-AppCheck '
      'ni usa el transporte de la app', () {
    final fuente = _leer('lib/core/red/fijacion_tls.dart');
    expect(fuente, isNot(contains('app_check')));
    expect(fuente, isNot(contains('X-Firebase-AppCheck')));
    expect(fuente, isNot(contains('badCertificateCallback')));
    final observacion = _leer('lib/core/red/observacion_tls.dart');
    expect(observacion, isNot(contains('app_check')));
    expect(observacion, isNot(contains('transporteHttpProvider')));
  });

  test('CA_049_12 CA_049_10 las señales no activan el bloqueo local ni la '
      'ventana segura y no salen del teléfono', () {
    final fuente = _leer('lib/core/plataforma/integridad_dispositivo.dart');
    expect(fuente, isNot(contains('bloqueo_local')));
    expect(fuente, isNot(contains('ventana_segura')));
    expect(fuente, isNot(contains('package:http')));
    expect(fuente, isNot(contains('cliente_api_provider')));
  });

  test('CA_049_05 ningún camino acepta certificados inválidos', () {
    for (final ruta in [
      'lib/core/red/fijacion_tls.dart',
      'lib/core/red/cliente_api_provider.dart',
    ]) {
      expect(
        _leer(ruta),
        isNot(contains('badCertificateCallback')),
        reason: ruta,
      );
    }
  });
}
