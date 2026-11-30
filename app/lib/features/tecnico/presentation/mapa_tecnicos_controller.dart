import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/tecnico/domain/buscar_tecnicos.dart';
import 'package:app/features/tecnico/presentation/perfil_publico_controller.dart';
import 'package:app/features/tecnico/tecnico_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Los grupos de la zona visible. Una consulta por zona: la respuesta de una
/// zona anterior nunca pisa a la actual. La copia para cuando no hay conexión
/// vive solo en memoria.
class MapaTecnicosController extends AsyncNotifier<ConFecha<List<GrupoMapa>>> {
  MapaTecnicosController(this.consulta);
  final ConsultaMapa consulta;

  @override
  Future<ConFecha<List<GrupoMapa>>> build() {
    ref.watch(sesionProvider.select((t) => t != null));
    return conCopia(
      ref,
      'mapa/$consulta',
      () => ref
          .watch(buscarTecnicosRepositoryProvider)
          .mapa(
            norte: consulta.norte,
            sur: consulta.sur,
            este: consulta.este,
            oeste: consulta.oeste,
            zoom: consulta.zoom,
            oficio: consulta.oficio,
          ),
    );
  }

  void reintentar() => ref.invalidateSelf();
}

final mapaTecnicosControllerProvider = AsyncNotifierProvider.autoDispose
    .family<MapaTecnicosController, ConFecha<List<GrupoMapa>>, ConsultaMapa>(
      MapaTecnicosController.new,
      retry: (_, _) => null,
    );
