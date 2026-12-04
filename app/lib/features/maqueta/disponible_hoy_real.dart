import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/maqueta/envio_de_visita.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

/// El interruptor «Disponible hoy» de Trabajo (spec 019, CA-D01; spec 036,
/// CA-33 a CA-35). Solo cambia con la respuesta del servidor.
class DisponibleHoyReal extends ConsumerStatefulWidget {
  const DisponibleHoyReal({super.key, this.disponibilidad});

  final ProviderListenable<AsyncValue<bool>>? disponibilidad;

  @override
  ConsumerState<DisponibleHoyReal> createState() => _DisponibleHoyState();
}

class _DisponibleHoyState extends ConsumerState<DisponibleHoyReal>
    with EnvioDeVisita {
  /// El último valor que confirmó el servidor en esta pantalla.
  bool? _confirmado;

  Future<void> _cambiar(bool disponible) async {
    final textos = AppLocalizations.of(context);
    var respuesta = false;
    final bien = await enviarUnaVez(textos.errorConflicto, () async {
      final r = await ref
          .read(horariosRepositoryProvider)
          .cambiarDisponibilidad(disponibleHoy: disponible);
      respuesta = r.disponibleHoy;
    });
    if (!bien) return;
    setState(() {
      enviando = false;
      _confirmado = respuesta;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final k = kc(context);
    // Un dato recién leído manda sobre lo confirmado antes en esta pantalla.
    final disponibilidad = widget.disponibilidad ?? disponibleHoyProvider;
    ref.listen(disponibilidad, (_, ahora) {
      if (ahora is AsyncData<bool> && !ahora.isLoading) {
        _confirmado = null;
        errorDeEnvio = null;
      }
    });
    // La tarjeta blanca del encabezado de «Trabajo» de la maqueta.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: k.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ref
          .watch(disponibilidad)
          .when(
            skipLoadingOnRefresh: false,
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: sMut(textos.trabajoDisponibleCargando),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: stack([
                sMut(
                  error is Failure
                      ? mensajeDeError(textos, error)
                      : textos.errorInesperado,
                ),
                BtnK(
                  textos.opinionesReintentar,
                  () => ref.invalidate(disponibleHoyProvider),
                  kind: Bk.ghost,
                  sm: true,
                ),
              ], gap: 8),
            ),
            data: (inicial) {
              final activo = _confirmado ?? inicial;
              return stack([
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: ExcludeSemantics(
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activo ? k.green : const Color(0xFF9AA7B6),
                        ),
                      ),
                    ),
                    title: T(
                      activo
                          ? textos.trabajoEstasDisponible
                          : textos.trabajoNoEstasDisponible,
                      size: 17,
                      w: FontWeight.w800,
                    ),
                    subtitle: sMut(
                      activo
                          ? textos.trabajoDisponibleSi
                          : textos.trabajoDisponibleNo,
                    ),
                    value: activo,
                    onChanged: enviando ? null : _cambiar,
                    // Los colores del interruptor de la maqueta (`Sw`).
                    activeThumbColor: Colors.white,
                    activeTrackColor: k.green,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFCFC4B4),
                    trackOutlineColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                  ),
                ),
                if (errorDeEnvio case final error?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: NoteK('red', 'help', error),
                  ),
              ], gap: 4);
            },
          ),
    );
  }
}
