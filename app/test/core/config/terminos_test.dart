// Spec 028 (TER-A1): la dirección de los términos que abre la app.
import 'package:app/core/config/terminos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CA_028_E01 por defecto es la página https de los términos', () {
    expect(
      terminosPorDefecto,
      'https://knock-frontend-production.up.railway.app/terminos/',
    );
    expect(direccionDeLosTerminos(), terminosPorDefecto);
    expect(urlDeLosTerminos.scheme, 'https');
    expect(urlDeLosTerminos.path, '/terminos/');
  });

  test('CA_028_E01 una dirección https sustituida se respeta', () {
    expect(
      direccionDeLosTerminos('https://knock.example/terminos/'),
      'https://knock.example/terminos/',
    );
  });

  test('CA_028_E01 lo que no es https o trae credenciales se ignora', () {
    for (final mala in [
      '',
      'http://knock.example/terminos/',
      'javascript:alert(1)',
      'file:///sdcard/terminos.html',
      'https://',
      'https://usuario:clave@knock.example/terminos/',
    ]) {
      expect(direccionDeLosTerminos(mala), terminosPorDefecto, reason: mala);
    }
  });
}
