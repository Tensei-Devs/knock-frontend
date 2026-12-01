// Spec 036 (CA-04, CA-21 y CA-25): el modelo de la app lleva solo lo que
// declara el contrato. Solo datos ficticios.
import 'package:app/features/tecnico/data/buscar_tecnicos_repository_api.dart';
import 'package:app/features/tecnico/data/perfil_publico_repository_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';

void main() {
  test(
    'CA_036_04 GET tecnicos: lee lo declarado y deja fuera lo demás',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk({
          'tecnicos': [
            {
              'id': 't-1',
              'nombre': 'Experto Uno',
              'verificacion': 'basica',
              'oficios': ['plo'],
              'telefono': '7710000000',
            },
          ],
          'nextCursor': 'c1',
        }),
      );
      final repo = BuscarTecnicosRepositoryApi(
        transporte: api.cliente,
        url: urlApiPrueba,
      );

      final pagina = await repo.listar(oficio: 'plo');

      final t = pagina.items.single;
      expect(
        (t.id, t.nombre, t.verificacion, t.oficios.join(), pagina.siguiente),
        ('t-1', 'Experto Uno', 'basica', 'plo', 'c1'),
      );
      expect(api.llamadas, ['GET tecnicos']);
      expect(api.peticiones.single.url.queryParameters, {'oficio': 'plo'});
    },
  );

  test('CA_036_21 llega-a-mi-colonia: solo «atiende», con la colonia en la '
      'consulta', () async {
    final api = ApiFalsa(
      (_) => jsonOk({'atiende': false, 'direccionTaller': 'Calle Ficticia 1'}),
    );
    final repo = PerfilPublicoRepositoryApi(
      transporte: api.cliente,
      url: urlApiPrueba,
    );

    expect(await repo.llegaAColonia('t-1', 'col-1'), isFalse);
    expect(api.llamadas, ['GET tecnicos/t-1/llega-a-mi-colonia']);
    expect(api.peticiones.single.url.queryParameters, {'colonia': 'col-1'});
  });

  test('CA_036_25 fotos-trabajos: id, dirección y cursor', () async {
    final api = ApiFalsa(
      (_) => jsonOk({
        'fotos': [
          {
            'id': 'f1',
            'url': 'https://almacen.knock.test/f1',
            'creadoEn': '2026-11-20T18:00:00Z',
            'clienteNombre': 'Cliente Ficticio',
          },
        ],
        'nextCursor': null,
      }),
    );
    final repo = PerfilPublicoRepositoryApi(
      transporte: api.cliente,
      url: urlApiPrueba,
    );

    final pagina = await repo.fotos('t-1');

    final f = pagina.fotos.single;
    expect(
      (f.id, f.url, pagina.siguiente),
      ('f1', 'https://almacen.knock.test/f1', null),
    );
  });
}
