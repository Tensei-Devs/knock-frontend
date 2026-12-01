import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';

/// Lo que se muestra mientras no hay oficios que elegir: cargando, vacío o
/// falla, siempre con su reintento (spec 036, CA-46).
class EstadoDeOficios extends StatelessWidget {
  const EstadoDeOficios({super.key});

  @override
  Widget build(BuildContext context) => MaqBuilder((context) {
    if (maq.oficiosError) return const AvisoOficios();
    final l = AppLocalizations.of(context);
    return stack([
      sMut(
        maq.oficiosIds == null
            ? l.tecnicosOficiosCargando
            : l.tecnicosOficiosVacio,
      ),
      BtnK(
        l.tecnicoReintentar,
        () => maq.reintentarOficios?.call(),
        kind: Bk.ghost,
        sm: true,
      ),
    ], gap: 8);
  });
}

/// Aviso cuando no se pudo pedir el catálogo de oficios al backend
/// (`GET /oficios`): no se inventan oficios, se ofrece reintentar.
class AvisoOficios extends StatelessWidget {
  const AvisoOficios({super.key});

  @override
  Widget build(BuildContext context) => ChipK(
    'No pudimos cargar los oficios. Toca para reintentar',
    onTap: () => maq.reintentarOficios?.call(),
  );
}
