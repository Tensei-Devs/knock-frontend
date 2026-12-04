import 'dart:async';

import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';

/// Una foto de un trabajo terminado: llena su espacio, avisa mientras carga o si
/// falla y al tocarla se ve completa (salvo que [alTocar] haga otra cosa).
class FotoDeTrabajoVista extends StatelessWidget {
  const FotoDeTrabajoVista(
    this.url, {
    super.key,
    required this.alto,
    this.ancho = double.infinity,
    this.alTocar,
  });

  final String url;
  final double alto;
  final double ancho;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fondo = kc(context).navySoft;
    Widget hueco(Widget hijo) => Container(
      width: ancho,
      height: alto,
      color: fondo,
      alignment: Alignment.center,
      child: hijo,
    );
    return Semantics(
      image: true,
      button: true,
      label: l.tecnicoFotoEtiqueta,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: GestureDetector(
          onTap: alTocar ?? () => verFotoDeTrabajo(context, url),
          child: Image.network(
            url,
            width: ancho,
            height: alto,
            fit: BoxFit.cover,
            frameBuilder: (_, hijo, cuadro, alInstante) => alInstante
                ? hijo
                : AnimatedOpacity(
                    opacity: cuadro == null ? 0 : 1,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    child: hijo,
                  ),
            loadingBuilder: (_, hijo, progreso) => progreso == null
                ? hijo
                : hueco(const CircularProgressIndicator(strokeWidth: 2)),
            errorBuilder: (_, _, _) =>
                hueco(const Icon(Icons.broken_image_outlined)),
          ),
        ),
      ),
    );
  }
}

/// La foto completa, con zoom.
void verFotoDeTrabajo(BuildContext context, String url) => unawaited(
  showDialog<void>(
    context: context,
    builder: (dialogo) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: MaterialLocalizations.of(dialogo).closeButtonTooltip,
                color: Colors.white,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(dialogo).pop(),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
