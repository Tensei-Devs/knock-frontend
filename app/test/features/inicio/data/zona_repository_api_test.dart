// Spec 017 (R-09, CA-09): la zona de un código postal se guarda bajo
// `catalogo/zonas/` 10 minutos y después se revalida con `If-None-Match`; la
// ubicación y el perfil nunca se guardan.
import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/features/inicio/data/zona_repository_api.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../soporte/api_falsa.dart';

const _cuerpo = {
  'enCobertura': true,
  'ciudadPiloto': 'Tula de Allende',
  'colonias': [
    {'id': '1', 'nombre': 'Centro', 'cp': '42800', 'municipio': 'Tula'},
  ],
};

void main() {
  late ApiFalsa api;
  late AlmacenCacheEnMemoria almacen;
  late DateTime reloj;
  late ZonaRepositoryApi repo;

  setUp(() {
    reloj = DateTime.utc(2026, 11, 30, 12);
    almacen = AlmacenCacheEnMemoria();
    api = ApiFalsa((_) => jsonOk(_cuerpo, h: {'etag': '"z1"'}));
    repo = ZonaRepositoryApi(
      transporte: api.transporte,
      url: urlApiPrueba,
      almacen: almacen,
      ahora: () => reloj,
    );
  });

  test(
    'CA_017_09 el código postal se guarda con clave solo del código',
    () async {
      final zona = await repo.porCodigoPostal('42800');

      expect(zona.colonias.single.nombre, 'Centro');
      final guardado = await almacen.leer('catalogo/zonas/42800');
      expect(guardado, isNotNull);
      expect(guardado!.etag, '"z1"');
      expect(guardado.guardadoEn, reloj);
    },
  );

  test(
    'CA_017_09 dentro de 10 minutos se reutiliza sin llamar al servidor',
    () async {
      await repo.porCodigoPostal('42800');
      reloj = reloj.add(const Duration(minutes: 9, seconds: 59));

      final zona = await repo.porCodigoPostal('42800');

      expect(zona.colonias.single.cp, '42800');
      expect(api.peticiones, hasLength(1));
    },
  );

  test(
    'CA_017_09 pasados 10 minutos revalida con If-None-Match y un 304 renueva',
    () async {
      await repo.porCodigoPostal('42800');
      reloj = reloj.add(const Duration(minutes: 10));
      api.responder = (_) => http.Response('', 304);

      final zona = await repo.porCodigoPostal('42800');

      expect(zona.colonias.single.nombre, 'Centro');
      expect(api.peticiones, hasLength(2));
      expect(api.peticiones.last.cabeceras['if-none-match'], '"z1"');
      // El 304 renovó la vigencia: otra consulta inmediata no llama.
      await repo.porCodigoPostal('42800');
      expect(api.peticiones, hasLength(2));
    },
  );

  test('CA_017_09 un 200 después de vencer reemplaza lo guardado', () async {
    await repo.porCodigoPostal('42800');
    reloj = reloj.add(const Duration(minutes: 11));
    api.responder = (_) => jsonOk(
      {
        'enCobertura': false,
        'ciudadPiloto': 'Tula de Allende',
        'colonias': <Object>[],
      },
      h: {'etag': '"z2"'},
    );

    final zona = await repo.porCodigoPostal('42800');

    expect(zona.enCobertura, isFalse);
    expect((await almacen.leer('catalogo/zonas/42800'))!.etag, '"z2"');
  });

  test('CA_017_09 si el servidor responde no-store no se guarda', () async {
    api.responder = (_) => jsonOk(_cuerpo, h: {'cache-control': 'no-store'});

    await repo.porCodigoPostal('42800');

    expect(await almacen.leer('catalogo/zonas/42800'), isNull);
  });

  test(
    'CA_017_09 un error del servidor no ensucia la caché ni se oculta',
    () async {
      api.responder = (_) => http.Response('', 503);

      await expectLater(
        repo.porCodigoPostal('42800'),
        throwsA(isA<ServicioNoDisponibleFailure>()),
      );
      expect(await almacen.leer('catalogo/zonas/42800'), isNull);
    },
  );

  test('CA_017_09 un cuerpo inválido no se guarda', () async {
    api.responder = (_) => jsonOk({'enCobertura': 'sí'});

    await expectLater(
      repo.porCodigoPostal('42800'),
      throwsA(isA<DatosInvalidosFailure>()),
    );
    expect(await almacen.leer('catalogo/zonas/42800'), isNull);
  });

  test(
    'CA_017_09 un código inválido no llama a la API ni crea clave',
    () async {
      await expectLater(
        repo.porCodigoPostal('42/../x'),
        throwsA(isA<DatosRechazadosFailure>()),
      );
      expect(api.peticiones, isEmpty);
    },
  );

  test(
    'CA_017_09 la raíz de composición usa la caché y pide con Bearer',
    () async {
      final compartida = AlmacenCacheEnMemoria();
      final c = contenedorConApi(
        api,
        extra: [almacenCacheProvider.overrideWithValue(compartida)],
      );
      addTearDown(c.dispose);

      final zonas = c.read(zonasRepositoryProvider);
      await zonas.porCodigoPostal('42800');
      await zonas.porCodigoPostal('42800');

      expect(zonas, isA<ZonaRepositoryApi>());
      expect(api.peticiones, hasLength(1));
      expect(api.peticiones.single.autorizacion, 'Bearer acc-A');
      expect(await compartida.leer('catalogo/zonas/42800'), isNotNull);
    },
  );
}
