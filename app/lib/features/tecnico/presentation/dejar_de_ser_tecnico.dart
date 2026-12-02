import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/cache_respuestas.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/features/tecnico/presentation/horarios_controller.dart';
import 'package:app/features/tecnico/presentation/perfil_publico_controller.dart';
import 'package:app/features/tecnico/presentation/reputacion_controller.dart';
import 'package:app/features/tecnico/presentation/servicios_controller.dart';
import 'package:app/features/tecnico/tecnico_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Dejar de ser técnico» (spec 036, PRO-A1 y PRO-A2): llama
/// `DELETE /tecnicos/me`. Con el 204 (o un 404, la cuenta ya no tenía perfil)
/// la app queda como cliente, sin cerrar la sesión, y se olvida todo lo del
/// perfil de técnico. Devuelve el error si no se pudo (un 409 no cambia nada);
/// `null` si salió bien.
final dejarDeSerTecnicoProvider = Provider<Future<Failure?> Function()>(
  (ref) => () async {
    try {
      await ref.read(miPerfilRepositoryProvider).dejarDeSerTecnico();
    } on NoEncontradoFailure {
      // Ya era cliente: se pone la vista como el servidor la tiene.
    } on Failure catch (falla) {
      return falla;
    }
    if (!ref.mounted) return null;
    ref.read(esTecnicoProvider.notifier).cambiar(esTecnico: false);
    ref.read(cacheRespuestasProvider).borrarTodo();
    try {
      await ref.read(almacenCacheProvider).borrarPrefijo('perfil/');
    } on Object {
      // Sin registro: la caché podría llevar datos de la persona.
    }
    if (!ref.mounted) return null;
    ref
      ..invalidate(miPerfilProvider)
      ..invalidate(miTecnicoIdProvider)
      ..invalidate(horariosControllerProvider)
      ..invalidate(misServiciosControllerProvider)
      ..invalidate(copiaDeServiciosProvider)
      ..invalidate(copiasPerfilProvider)
      ..invalidate(disponibleHoyProvider);
    olvidarCopiaDeReputacion(ref);
    return null;
  },
);
