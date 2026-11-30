import 'package:app/core/red/paginas_por_cursor.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/tecnico/domain/buscar_tecnicos.dart';
import 'package:app/features/tecnico/presentation/perfil_publico_controller.dart';
import 'package:app/features/tecnico/tecnico_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef FiltrosTecnicos = ({
  String? oficio,
  bool verificados,
  bool disponibles,

  /// `distancia`, `calificacion` o `recomendadas`; `null` es el orden del
  /// servidor.
  String? orden,

  /// 3, 5, 8 o 12 km alrededor de [lat] y [lng].
  int? radioKm,
  String? lat,
  String? lng,
});

class ListaTecnicosController extends AsyncNotifier<ConFecha<PaginaTecnicos>>
    with PaginasPorCursor<ConFecha<PaginaTecnicos>> {
  ListaTecnicosController(this.filtros);
  final FiltrosTecnicos filtros;

  @override
  Future<ConFecha<PaginaTecnicos>> build() {
    ref.watch(sesionProvider.select((t) => t != null));
    return conCopia(ref, _claveDeCopia, _pedir);
  }

  /// Sin las coordenadas: la copia no las guarda (spec 036, §5).
  String get _claveDeCopia =>
      'lista/${filtros.oficio}/${filtros.verificados}/'
      '${filtros.disponibles}/${filtros.orden}/${filtros.radioKm}';

  Future<PaginaTecnicos> _pedir([String? cursor]) => ref
      .read(buscarTecnicosRepositoryProvider)
      .listar(
        oficio: filtros.oficio,
        soloVerificados: filtros.verificados ? true : null,
        disponibleHoy: filtros.disponibles ? true : null,
        orden: filtros.orden,
        radioKm: filtros.radioKm?.toString(),
        lat: filtros.lat,
        lng: filtros.lng,
        cursor: cursor,
      );

  void reintentar() => ref.invalidateSelf();

  @override
  String? cursorDe(ConFecha<PaginaTecnicos> pagina) =>
      pagina.copiaDel == null ? pagina.datos.siguiente : null;

  @override
  Future<ConFecha<PaginaTecnicos>> pedirPagina(String cursor) async =>
      ConFecha(await _pedir(cursor));

  @override
  ConFecha<PaginaTecnicos> unirPaginas(
    ConFecha<PaginaTecnicos> actual,
    ConFecha<PaginaTecnicos> siguiente,
  ) => ConFecha(
    PaginaTecnicos(
      unirSinRepetir(actual.datos.items, siguiente.datos.items, (t) => t.id),
      siguiente.datos.siguiente,
    ),
  );
}

final listaTecnicosControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ListaTecnicosController, ConFecha<PaginaTecnicos>, FiltrosTecnicos>(
      ListaTecnicosController.new,
      retry: (_, _) => null,
    );
