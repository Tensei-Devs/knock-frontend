// Arreglos del 3-dic: hora sin «:», técnicos sin sesión y chat con una
// persona que eliminó su cuenta.
import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/cliente_autenticado.dart';
import 'package:app/core/validacion/validadores.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _escribir(String texto) => TipoCampo.hora.formateadores().fold(
  texto,
  (actual, f) => f
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: actual))
      .text,
);

void main() {
  test('la hora pone los dos puntos sola', () {
    expect(_escribir('0930'), '09:30');
    expect(_escribir('1745'), '17:45');
    expect(_escribir('930'), '09:30');
    expect(_escribir('17'), '17');
    expect(_escribir('09:30'), '09:30');
    expect(TipoCampo.hora.validar(_escribir('930')), isNull);
  });

  group('sin sesión', () {
    final peticiones = <http.BaseRequest>[];
    final cliente = ClienteAutenticado(
      MockClient((r) async {
        peticiones.add(r);
        return http.Response('{}', 200);
      }),
      urlBase: 'https://api.ejemplo.test',
      leer: () => null,
      renovar: (_) async => null,
      cerrar: () async {},
    );
    Uri ruta(String r) => Uri.parse('https://api.ejemplo.test/api/v1/$r');

    test('la lista y el mapa de técnicos salen sin token', () async {
      peticiones.clear();
      await cliente.get(ruta('tecnicos'));
      await cliente.get(ruta('mapa/tecnicos?zoom=13'));
      expect(peticiones, hasLength(2));
      expect(
        peticiones.any((p) => p.headers.containsKey('Authorization')),
        isFalse,
      );
    });

    test('el alta de técnico sigue exigiendo sesión', () async {
      await expectLater(
        cliente.post(ruta('tecnicos')),
        throwsA(isA<NoAutorizadoFailure>()),
      );
    });
  });
}
