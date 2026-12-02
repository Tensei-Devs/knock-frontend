import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Configuración → «Bloquear Knock con el desbloqueo de tu teléfono» (spec 048,
/// parte B). Apagado por omisión. Encenderlo y apagarlo piden el desbloqueo del
/// teléfono; sin ningún desbloqueo configurado el ajuste queda deshabilitado
/// con su explicación (CA-12).
class SeccionBloqueo extends ConsumerStatefulWidget {
  const SeccionBloqueo({super.key});

  @override
  ConsumerState<SeccionBloqueo> createState() => _SeccionBloqueoState();
}

class _SeccionBloqueoState extends ConsumerState<SeccionBloqueo> {
  late final Future<bool> _disponible = ref
      .read(bloqueoLocalProvider.notifier)
      .disponible();

  Future<void> _cambiar(bool encender) async {
    final motivo = AppLocalizations.of(context).bloqueoMotivo;
    final bloqueo = ref.read(bloqueoLocalProvider.notifier);
    await (encender ? bloqueo.activar(motivo) : bloqueo.desactivar(motivo));
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final activo = ref.watch(bloqueoLocalProvider).activo;
    return FutureBuilder<bool>(
      future: _disponible,
      builder: (context, instantanea) {
        final disponible = instantanea.data ?? false;
        // Aunque no haya desbloqueo, un bloqueo ya encendido se puede apagar.
        final habilitado = disponible || activo;
        return SwitchListTile(
          title: Text(textos.bloqueoAjusteTitulo),
          subtitle: Text(
            habilitado
                ? textos.bloqueoAjusteExplicacion
                : textos.bloqueoSinDesbloqueo,
          ),
          value: activo,
          onChanged: habilitado ? _cambiar : null,
        );
      },
    );
  }
}
