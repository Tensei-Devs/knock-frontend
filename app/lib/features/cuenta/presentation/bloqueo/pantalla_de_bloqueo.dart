import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/core/tema/tokens.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pantalla de bloqueo local (spec 048, CA-09 y CA-10). Pide el desbloqueo del
/// teléfono una vez al aparecer; si falla o se cancela, se queda aquí con
/// «Desbloquear» y «Cerrar sesión», sin pedirlo en bucle.
class PantallaDeBloqueo extends ConsumerStatefulWidget {
  const PantallaDeBloqueo({super.key});

  @override
  ConsumerState<PantallaDeBloqueo> createState() => _PantallaDeBloqueoState();
}

class _PantallaDeBloqueoState extends ConsumerState<PantallaDeBloqueo> {
  bool _sinDesbloqueo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _desbloquear());
  }

  Future<void> _desbloquear() async {
    final bloqueo = ref.read(bloqueoLocalProvider.notifier);
    final motivo = AppLocalizations.of(context).bloqueoMotivo;
    final disponible = await bloqueo.disponible();
    if (!mounted) return;
    setState(() => _sinDesbloqueo = !disponible);
    if (disponible) await bloqueo.desbloquear(motivo);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Espaciado.cuerpo),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(
                  child: Icon(Icons.lock_outline, size: 56),
                ),
                const SizedBox(height: Espaciado.bloque),
                Semantics(
                  header: true,
                  child: Text(
                    textos.bloqueoTitulo,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                if (_sinDesbloqueo) ...[
                  const SizedBox(height: Espaciado.bloque),
                  Text(
                    textos.bloqueoSinDesbloqueo,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: Espaciado.bloque),
                if (!_sinDesbloqueo)
                  FilledButton(
                    onPressed: _desbloquear,
                    child: Text(textos.bloqueoDesbloquear),
                  ),
                TextButton(
                  onPressed: () => ref
                      .read(perfilControllerProvider.notifier)
                      .cerrarSesion(),
                  child: Text(textos.cuentaCerrarSesion),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
