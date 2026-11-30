import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/preferencias/almacen_preferencias.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/features/inicio/data/colonias_repository_http.dart';
import 'package:app/features/inicio/data/colonias_repository_simulado.dart';
import 'package:app/features/inicio/data/lista_espera_repository_http.dart';
import 'package:app/features/inicio/data/ubicacion_geolocator_repository.dart';
import 'package:app/features/inicio/data/zona_local_repository.dart';
import 'package:app/features/inicio/data/zona_repository_api.dart';
import 'package:app/features/inicio/data/zonas_repository_simulado.dart';
import 'package:app/features/inicio/domain/colonias_repository.dart';
import 'package:app/features/inicio/domain/ubicacion_repository.dart';
import 'package:app/features/inicio/domain/zonas_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repositorio de ubicación de la app (raíz de composición: es lo único que
/// junta `data/` con el resto, para que `presentation/` no importe `data/`).
/// Las pruebas lo reemplazan por uno falso.
final ubicacionRepositoryProvider = Provider<UbicacionRepository>(
  (ref) => UbicacionGeolocatorRepository(),
);

/// Raíz de composición de la colonia: API real con `KNOCK_API_URL` válida
/// (por el transporte con sesión: la ruta pide Bearer); sin ella, respuesta
/// SIMULADA solo fuera de `release` (spec 026, R-10).
final coloniasRepositoryProvider = Provider<ColoniasRepository>((ref) {
  if (!usaApiReal(ref)) return const ColoniasRepositorySimulado();
  return ColoniasRepositoryHttp(
    transporte: ref.watch(transporteApiProvider),
    url: ref.watch(urlApiProvider),
  );
});

/// Raíz de composición de la zona por código postal (spec 017): API real con
/// `KNOCK_API_URL` válida y caché de 10 minutos bajo `catalogo/zonas/` (R-09);
/// sin ella, respuesta SIMULADA solo fuera de `release`.
final zonasRepositoryProvider = Provider<ZonasRepository>((ref) {
  if (!usaApiReal(ref)) return const ZonasRepositorySimulado();
  return ZonaRepositoryApi(
    transporte: ref.watch(transporteApiProvider),
    url: ref.watch(urlApiProvider),
    almacen: ref.watch(almacenCacheProvider),
  );
});

/// Raíz de composición de la lista de espera (spec 017, R-08).
final listaEsperaRepositoryProvider = Provider<ListaEsperaRepository>((ref) {
  if (!usaApiReal(ref)) return const ListaEsperaRepositorySimulado();
  return ListaEsperaRepositoryHttp(
    transporte: ref.watch(transporteApiProvider),
    url: ref.watch(urlApiProvider),
  );
});

/// La zona guardada en el teléfono (spec 017, R-10): Inicio la muestra sin
/// conexión y el cierre de sesión la borra.
final zonaLocalRepositoryProvider = Provider<ZonaLocalRepository>(
  (ref) => ZonaLocalRepository(
    almacen: ref.watch(almacenPreferenciasProvider),
    cache: ref.watch(almacenCacheProvider),
  ),
);

/// Avanza cada vez que cambia la zona guardada, para que Inicio la vuelva a
/// leer.
class ZonaRevision extends Notifier<int> {
  @override
  int build() => 0;

  void avanzar() => state++;
}

final zonaRevisionProvider = NotifierProvider<ZonaRevision, int>(
  ZonaRevision.new,
);
