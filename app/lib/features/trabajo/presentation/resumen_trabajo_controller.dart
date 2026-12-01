import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/trabajo/cotizar_providers.dart';
import 'package:app/features/trabajo/domain/resumen_de_trabajo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final resumenTrabajoProvider =
    AsyncNotifierProvider.autoDispose<
      ResumenTrabajoController,
      ResumenDeTrabajo
    >(ResumenTrabajoController.new, retry: (_, _) => null);

class ResumenTrabajoController extends AsyncNotifier<ResumenDeTrabajo> {
  late ResumenTrabajoRepository _repositorio;
  late Completer<void> _cancelar;
  bool _paginando = false;

  @override
  Future<ResumenDeTrabajo> build() async {
    ref.watch(sesionProvider);
    final cancelar = _cancelar = Completer<void>();
    ref.onDispose(cancelar.complete);
    _paginando = false;
    _repositorio = ref.watch(resumenTrabajoRepositoryProvider);
    return _repositorio.consultar(cancelar: cancelar.future);
  }

  Future<Failure?> cargarTerminadas() async {
    final actual = state.isLoading ? null : state.asData?.value;
    final cursor = actual?.terminadas.siguiente;
    if (_paginando || actual == null || cursor == null) return null;
    final cancelar = _cancelar;
    _paginando = true;
    try {
      final nueva = await _repositorio.consultar(
        cursor: cursor,
        cancelar: cancelar.future,
      );
      if (cancelar.isCompleted || !ref.mounted) return null;
      final ids = actual.terminadas.items.map((item) => item.id).toSet();
      state = AsyncData((
        disponibleHoy: actual.disponibleHoy,
        verificacion: actual.verificacion,
        nivel: actual.nivel,
        visitas: actual.visitas,
        cotizaciones: actual.cotizaciones,
        terminadas: (
          items: [
            ...actual.terminadas.items,
            ...nueva.terminadas.items.where((item) => ids.add(item.id)),
          ],
          siguiente: nueva.terminadas.siguiente == cursor
              ? null
              : nueva.terminadas.siguiente,
        ),
        trabajosTerminados: actual.trabajosTerminados,
        calificacion: actual.calificacion,
      ));
      return null;
    } on Failure catch (falla) {
      return cancelar.isCompleted ? null : falla;
    } finally {
      if (!cancelar.isCompleted) _paginando = false;
    }
  }
}
