import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/paginas_por_cursor.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/reportes/domain/reporte.dart';
import 'package:app/features/reportes/reportes_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Los bloqueos hechos desde un chat (spec 052): páginas por cursor y
/// deshacer por `bloqueoId`. El chat bloquea con el repositorio y luego
/// invalida esta lista, para no pedirla desde la conversación. No guarda nada
/// en el teléfono y ninguna acción se reintenta sola.
class BloqueosDeChatController extends AsyncNotifier<PaginaBloqueosDeChat>
    with PaginasPorCursor<PaginaBloqueosDeChat> {
  @override
  Future<PaginaBloqueosDeChat> build() {
    // Al abrir o cerrar una sesión se vuelve a pedir: nada pasa a otra cuenta.
    ref.watch(sesionProvider.select((tokens) => tokens != null));
    return ref.watch(bloqueosDeChatRepositoryProvider).bloqueadosDesdeChat();
  }

  void reintentar() => ref.invalidateSelf();

  @override
  String? cursorDe(PaginaBloqueosDeChat pagina) => pagina.siguiente;

  @override
  Future<PaginaBloqueosDeChat> pedirPagina(String cursor) => ref
      .read(bloqueosDeChatRepositoryProvider)
      .bloqueadosDesdeChat(cursor: cursor);

  @override
  PaginaBloqueosDeChat unirPaginas(
    PaginaBloqueosDeChat actual,
    PaginaBloqueosDeChat siguiente,
  ) => PaginaBloqueosDeChat(
    unirSinRepetir(actual.items, siguiente.items, (e) => e.bloqueoId),
    siguiente.siguiente,
  );

  /// Deshace un bloqueo de cualquier origen por su id (CA-06).
  Future<Failure?> desbloquear(String bloqueoId) async {
    try {
      await ref
          .read(bloqueosDeChatRepositoryProvider)
          .desbloquearPorId(bloqueoId);
    } on Failure catch (falla) {
      return falla;
    }
    ref.invalidateSelf();
    return null;
  }
}

/// Sin reintento automático: la persona decide con Reintentar.
final bloqueosDeChatControllerProvider =
    AsyncNotifierProvider<BloqueosDeChatController, PaginaBloqueosDeChat>(
      BloqueosDeChatController.new,
      retry: (_, _) => null,
    );
