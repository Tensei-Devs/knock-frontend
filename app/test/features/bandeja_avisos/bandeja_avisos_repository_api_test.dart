// Spec 034, CA-01, CA-04, CA-06, CA-09 y CA-11: el repositorio lee solo lo que
// declara el contrato y llama a la ruta que corresponde.
import 'package:app/features/bandeja_avisos/data/bandeja_avisos_repository_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';

BandejaAvisosRepositoryApi _repo(ApiFalsa api) =>
    BandejaAvisosRepositoryApi(transporte: api.transporte, url: urlApiPrueba);

void main() {
  test(
    'CA_034_01 lista los avisos y descarta lo que el contrato no declara',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk({
          'items': [
            {
              'id': 'a1',
              'tipo': 'cotizaciones',
              'comoRol': 'cliente',
              'titulo': 'Nueva cotización',
              'texto': 'Llegó una cotización',
              'destino': {'campoSinContrato': 'x'},
              'leido': false,
              'creadoEn': '2026-11-20T18:00:00Z',
              'campoExtra': 'no debe leerse',
            },
          ],
          'siguienteCursor': 'c2',
        }),
      );
      final pagina = await _repo(api).listar(cursor: 'c1');
      expect(api.llamadas, ['GET avisos']);
      expect(api.peticiones.single.url.queryParameters, {'cursor': 'c1'});
      expect(pagina.siguiente, 'c2');
      final aviso = pagina.items.single;
      expect(aviso.id, 'a1');
      expect(aviso.titulo, 'Nueva cotización');
      expect(aviso.leido, isFalse);
      expect(aviso.creadoEn, DateTime.utc(2026, 11, 20, 18));
      expect('$aviso', isNot(contains('Nueva cotización')));
    },
  );

  test('CA_034_04 el contador trae la cantidad y si pasa de 99', () async {
    final api = ApiFalsa((_) => jsonOk({'cantidad': 99, 'masDe99': true}));
    final sinLeer = await _repo(api).sinLeer();
    expect(api.llamadas, ['GET avisos/no-leidos/contador']);
    expect(sinLeer.cantidad, 99);
    expect(sinLeer.masDe99, isTrue);
  });

  test(
    'CA_034_06 marcar un aviso envía un POST a su ruta, sin cuerpo',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk(const <String, Object?>{}, estado: 204),
      );
      await _repo(api).marcarLeido('a 1');
      expect(api.llamadas, ['POST avisos/a%201/leido']);
      expect(api.peticiones.single.cuerpo, isEmpty);
    },
  );

  test('CA_034_09 marcar todos envía un POST a /avisos/leidos', () async {
    final api = ApiFalsa((_) => jsonOk(const <String, Object?>{}, estado: 204));
    await _repo(api).marcarTodos();
    expect(api.llamadas, ['POST avisos/leidos']);
    expect(api.peticiones.single.cuerpo, isEmpty);
  });

  test('CA_034_11 las preferencias traen tipo, activo y apagable', () async {
    final api = ApiFalsa(
      (_) => jsonOk({
        'tipos': [
          {
            'tipo': 'promociones',
            'activo': false,
            'apagable': true,
            'campoExtra': 1,
          },
        ],
      }),
    );
    final preferencias = await _repo(api).preferencias();
    expect(api.llamadas, ['GET me/preferencias-avisos']);
    final p = preferencias.single;
    expect((p.tipo, p.activo, p.apagable), ('promociones', false, true));
  });
}
