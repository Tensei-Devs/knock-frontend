import 'dart:async';

import 'package:app/core/notificaciones/registro_dispositivo_controller.dart';
import 'package:app/core/notificaciones/temas_notificacion.dart';
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/sesion/sesion_provider.dart'
    show sesionIniciadaProvider;
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/privacidad.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pone al día las suscripciones a los temas de FCM según los consentimientos
/// del servidor (spec 012, TEM-01 y TEM-02): con sesión y permiso de
/// notificaciones, solo los consentimientos opcionales vigentes; sin ellos, ni
/// un tema. Si no se pueden leer los consentimientos no se toca nada.
final reconciliarTemasProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    final temas = ref.read(temasNotificacionControllerProvider.notifier);
    if (!ref.read(sesionIniciadaProvider)) return temas.desuscribirTodos();
    final permiso = await ref
        .read(gestorPermisosProvider)
        .estado(PermisoApp.notificaciones);
    if (!ref.mounted) return;
    if (!permiso.concedida) return temas.desuscribirTodos();
    final consentimientos = await ref
        .read(privacidadRepositoryProvider)
        .consentimientos()
        .then<List<Consentimiento>?>(
          (lista) => lista,
          onError: (Object _) => null,
        );
    if (consentimientos == null || !ref.mounted) return;
    return temas.reconciliar({
      for (final c in consentimientos)
        if (c.vigente && temasDeConsentimiento.contains(c.tipo)) c.tipo,
    });
  },
);

/// Reconcilia al abrir la app con sesión y cada vez que se inicia o se cierra
/// una (spec 012, TEM-02). Lo observa la raíz de la app.
final temasSincronizadosProvider = Provider<void>((ref) {
  ref.watch(sesionIniciadaProvider);
  // Conceder el permiso registra el teléfono: también se reconcilia entonces.
  ref.watch(registroDispositivoControllerProvider);
  unawaited(ref.read(reconciliarTemasProvider)().catchError((Object _) {}));
});
