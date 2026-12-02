import 'package:app/features/visita/domain/agenda.dart';
import 'package:app/features/visita/data/agenda_repository_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('CA_040_01 lee la agenda autenticada y conserva el cursor', () async {
    final cliente = MockClient((r) async {
      expect(r.method, 'GET');
      expect(r.url.path, '/api/v1/agenda');
      expect(r.url.queryParameters['Cursor'], 'c1');
      return http.Response(
        '{"items":[{"id":"v1","estado":"confirmada","modalidad":"domicilio",'
        '"fechaHora":"2026-11-27T12:00:00Z","dia":"2026-11-27",'
        '"hora":"12:00","precio":100}],"nextCursor":"c2"}',
        200,
      );
    });
    final repo = AgendaRepositoryApi(
      transporte: cliente,
      url: 'https://example.test',
    );
    final pagina = await repo.listar(cursor: 'c1');
    expect(pagina.items.single.id, 'v1');
    expect(pagina.items.single.precio, 100);
    expect(pagina.siguiente, 'c2');
  });

  Future<PaginaAgenda> leer(String items) {
    final repo = AgendaRepositoryApi(
      transporte: MockClient(
        (_) async => http.Response('{"items":[$items]}', 200),
      ),
      url: 'https://example.test',
    );
    return repo.listar();
  }

  String item(String id, String zona) =>
      '{"id":"$id","estado":"confirmada","modalidad":"domicilio",'
      '"fechaHora":"2026-11-27T12:00:00Z","dia":"2026-11-27",'
      '"hora":"12:00","precio":100,"zona":$zona}';

  test('CA_040_E01 lee la zona de cada elemento como número', () async {
    final pagina = await leer(item('v1', '{"lat":20.5,"lng":"-100.25"}'));
    expect(pagina.items.single.zona?.lat, 20.5);
    expect(pagina.items.single.zona?.lng, -100.25);
  });

  test(
    'CA_040_E02 sin zona o con una inservible queda solo en la lista',
    () async {
      final pagina = await leer(
        [
          item('a', 'null'),
          item('b', '{"lat":95,"lng":0}'),
          item('c', '{"lat":"x","lng":1}'),
        ].join(','),
      );
      expect(pagina.items.map((v) => v.id), ['a', 'b', 'c']);
      expect(pagina.items.every((v) => v.zona == null), isTrue);
    },
  );
}
