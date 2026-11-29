// Spec 052: bloquear desde el chat, por conversación (backend 066, §5.1).
// Solo datos ficticios.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/reportes/data/reportes_repository_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';

ReportesRepositoryApi _repo(ApiFalsa api) =>
    ReportesRepositoryApi(transporte: api.cliente, url: urlApiPrueba);

void main() {
  test(
    'CA_052_04 bloquea por conversación sin cuerpo ni id de persona',
    () async {
      final api = ApiFalsa((_) => jsonOk({'bloqueoId': 'b-1'}, estado: 201));

      final bloqueoId = await _repo(api).bloquearConversacion('c-1');

      final p = api.peticiones.single;
      expect('$p', 'POST me/bloqueos/conversaciones/c-1');
      expect(p.cuerpo, isEmpty);
      expect(bloqueoId, 'b-1');
    },
  );

  test('CA_052_06 deshace por bloqueoId con una sola petición', () async {
    final api = ApiFalsa((_) => http.Response('', 204));

    await _repo(api).desbloquearPorId('b-1');

    expect(api.llamadas, ['DELETE me/bloqueos/b-1']);
  });

  test('CA_052_07 cada error del bloqueo llega como su Failure', () async {
    Future<String> con(int estado, [String? code]) => _repo(
      ApiFalsa(
        (_) => code == null
            ? http.Response('', estado)
            : jsonOk({'code': code}, estado: estado),
      ),
    ).bloquearConversacion('c-1');

    await expectLater(
      con(404, 'conversation_not_found'),
      throwsA(isA<NoEncontradoFailure>()),
    );
    await expectLater(con(422), throwsA(isA<NoEncontradoFailure>()));
    await expectLater(
      con(409, 'already_blocked'),
      throwsA(isA<YaBloqueadoFailure>()),
    );
    await expectLater(
      con(503, 'messaging_unavailable'),
      throwsA(isA<ServicioNoDisponibleFailure>()),
    );
  });

  test(
    'CA_052_07 deshacer un bloqueo que ya no existe es NoEncontrado',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk({'code': 'block_not_found'}, estado: 404),
      );

      await expectLater(
        _repo(api).desbloquearPorId('b-1'),
        throwsA(isA<NoEncontradoFailure>()),
      );
    },
  );

  test('CA_052_08 un 401 llega como NoAutorizadoFailure', () async {
    final api = ApiFalsa((_) => http.Response('', 401));

    await expectLater(
      _repo(api).bloquearConversacion('c-1'),
      throwsA(isA<NoAutorizadoFailure>()),
    );
    await expectLater(
      _repo(api).desbloquearPorId('b-1'),
      throwsA(isA<NoAutorizadoFailure>()),
    );
  });

  test(
    'CA_052_09 lee la lista de chat con 20 por página y su cursor',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk({
          'items': [
            {
              'bloqueoId': 'b-1',
              'etiqueta': 'Marcos R. · Plomería',
              'bloqueadoEn': '2026-11-28T10:00:00Z',
            },
          ],
          'nextCursor': 'k2',
        }),
      );

      final pagina = await _repo(api).bloqueadosDesdeChat(cursor: 'k1');

      final p = api.peticiones.single;
      expect(p.ruta, 'me/bloqueos/conversaciones');
      expect(p.url.queryParameters, {'cursor': 'k1', 'limite': '20'});
      expect(pagina.siguiente, 'k2');
      final b = pagina.items.single;
      expect((b.bloqueoId, b.etiqueta), ('b-1', 'Marcos R. · Plomería'));
      expect(b.bloqueadoEn, DateTime.utc(2026, 11, 28, 10));
    },
  );
}
