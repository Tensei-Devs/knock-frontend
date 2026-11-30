// Spec 017 (R-10, R-16, CA-13): la zona guardada se lee sin conexión y se
// borra, junto con la caché `catalogo/zonas/*`, al cerrar sesión.
import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/preferencias/almacen_preferencias.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/inicio/data/zona_local_repository.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _centro = Colonia(
  id: '1',
  nombre: 'Centro',
  cp: '42800',
  municipio: 'Tula',
);

final _entrada = EntradaCache(
  cuerpo: '{}',
  guardadoEn: DateTime.utc(2026, 11, 30),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AlmacenPreferenciasEnMemoria preferencias;
  late AlmacenCacheEnMemoria cache;
  late ZonaLocalRepository repo;

  setUp(() {
    preferencias = AlmacenPreferenciasEnMemoria();
    cache = AlmacenCacheEnMemoria();
    repo = ZonaLocalRepository(almacen: preferencias, cache: cache);
  });

  test(
    'CA_017_13 la zona guardada se lee igual y no lleva coordenadas',
    () async {
      expect(repo.leer(), isNull);

      await repo.guardar(_centro);

      final leida = repo.leer()!;
      expect(
        (leida.id, leida.nombre, leida.cp, leida.municipio),
        ('1', 'Centro', '42800', 'Tula'),
      );
    },
  );

  test('CA_017_13 borrarZonaLocal vacía knock.zona y catalogo/zonas pero no otras cachés', () async {
    await repo.guardar(_centro);
    await cache.guardar('catalogo/zonas/42800', _entrada);
    await cache.guardar('catalogo/zonas/42500', _entrada);
    await cache.guardar('catalogo/oficios', _entrada);

    await repo.borrarZonaLocal();

    expect(repo.leer(), isNull);
    expect(await cache.leer('catalogo/zonas/42800'), isNull);
    expect(await cache.leer('catalogo/zonas/42500'), isNull);
    expect(await cache.leer('catalogo/oficios'), isNotNull);
  });

  test('CA_017_13 cerrar sesión llama al borrado y la cuenta siguiente no ve la zona', () async {
    await repo.guardar(_centro);
    await cache.guardar('catalogo/zonas/42800', _entrada);
    final contenedor = ProviderContainer(
      overrides: [
        almacenPreferenciasProvider.overrideWithValue(preferencias),
        almacenCacheProvider.overrideWithValue(cache),
      ],
    );
    addTearDown(contenedor.dispose);

    await contenedor.read(sesionProvider.notifier).cerrar();

    expect(contenedor.read(zonaLocalRepositoryProvider).leer(), isNull);
    expect(await cache.leer('catalogo/zonas/42800'), isNull);
  });

  test(
    'CA_017_13 sobre shared_preferences usa la clave knock.zona y se borra',
    () async {
      SharedPreferences.setMockInitialValues({});
      final shared = await SharedPreferences.getInstance();
      final almacen = AlmacenPreferenciasShared(shared);
      final real = ZonaLocalRepository(
        almacen: almacen,
        cache: AlmacenCacheShared(shared),
      );

      await real.guardar(_centro);
      expect(shared.getKeys().where((k) => k.startsWith('knock.zona')), [
        'knock.zona',
      ]);
      expect(shared.getString('knock.zona'), isNot(contains('lat')));
      expect(real.leer()!.nombre, 'Centro');

      await real.borrarZonaLocal();
      expect(shared.containsKey('knock.zona'), isFalse);
    },
  );

  test('CA_017_13 una zona dañada se ignora sin lanzar', () async {
    SharedPreferences.setMockInitialValues({'knock.zona': 'no es json'});
    final shared = await SharedPreferences.getInstance();
    final real = ZonaLocalRepository(
      almacen: AlmacenPreferenciasShared(shared),
      cache: AlmacenCacheEnMemoria(),
    );

    expect(real.leer(), isNull);
  });
}
