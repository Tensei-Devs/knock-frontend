// Spec 017 (R-15, CA-14): la lista de espera es idempotente por persona y
// código postal; repetir el registro no es un error ni se reintenta.
import 'package:app/features/inicio/data/lista_espera_repository_http.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(String cuerpo, int estado) => http.Response(
  cuerpo,
  estado,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('CA_017_14 un 200 con yaRegistrado no es error, no reintenta y no manda Idempotency-Key', () async {
    final peticiones = <http.Request>[];
    final repo = ListaEsperaRepositoryHttp(
      transporte: MockClient((p) async {
        peticiones.add(p);
        return _json(
          '{"id":"1","cp":"99999","creadoEn":"2026-11-30T10:00:00Z",'
          '"yaRegistrado":true}',
          200,
        );
      }),
      url: 'https://api.ejemplo.invalid',
    );

    final registro = await repo.registrar(cp: '99999');

    expect(registro.yaRegistrado, isTrue);
    expect(registro.cp, '99999');
    expect(peticiones, hasLength(1));
    expect(
      peticiones.single.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('idempotency-key')),
    );
    expect(peticiones.single.body, '{"cp":"99999"}');
  });
}
