import 'dart:async';

import 'package:app/features/maqueta/textos_de_verificacion.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Paso 2: una foto a la vez, solo con la cámara (spec 018).
class PasoDeCaptura extends ConsumerWidget {
  const PasoDeCaptura({super.key, required this.estado});

  final EstadoDeEnvio estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final tipo = estado.actual!;
    final rechazo = estado.rechazo;
    return stack([
      h2(nombreDeFoto(textos, tipo)),
      T(
        tipo.esIne ? textos.fotoInstruccionIne : textos.fotoInstruccionSelfie,
        size: 15,
      ),
      if (rechazo != null)
        Semantics(
          liveRegion: true,
          child: NoteK('red', 'camera', textoDeRevision(textos, rechazo)),
        ),
      if (estado.sinCamara) NoteK('red', 'camera', textos.fotoSinCamara),
      BtnK(
        rechazo == null ? textos.fotoTomar : textos.fotoRepetir,
        () => unawaited(
          ref.read(envioDeVerificacionControllerProvider.notifier).tomarFoto(),
        ),
        icon: 'camera',
        busy: estado.tomando,
      ),
      _Miniaturas(estado: estado),
    ], gap: 12);
  }
}

/// Paso 3: revisar y enviar.
class PasoDeRevision extends ConsumerWidget {
  const PasoDeRevision({super.key, required this.estado});

  final EstadoDeEnvio estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    return stack([
      h2(textos.verificacionRevisar),
      _Miniaturas(estado: estado),
      if (estado.subiendo > 0)
        Semantics(
          liveRegion: true,
          child: sMut(
            textos.verificacionSubiendo(
              estado.subiendo,
              estado.nivel.fotos.length,
            ),
          ),
        ),
      BtnK(
        textos.verificacionEnviar,
        () => unawaited(
          ref.read(envioDeVerificacionControllerProvider.notifier).enviar(),
        ),
        busy: estado.enviando,
      ),
    ], gap: 12);
  }
}

class _Miniaturas extends ConsumerWidget {
  const _Miniaturas({required this.estado});

  final EstadoDeEnvio estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    return stack([
      for (final tipo in estado.nivel.fotos)
        if (estado.fotos[tipo] case final foto?) ...[
          _Miniatura(key: ValueKey(tipo), foto: foto),
          if (!estado.confirmadas.contains(tipo))
            BtnK(
              textos.fotoRepetirDe(nombreDeFoto(textos, tipo)),
              () => ref
                  .read(envioDeVerificacionControllerProvider.notifier)
                  .repetir(tipo),
              kind: Bk.ghost,
              enabled: !estado.enviando,
            ),
        ],
    ], gap: 8);
  }
}

/// La vista previa de una foto en memoria. Al quitarse de la pantalla sale
/// también de la caché de imágenes de Flutter.
class _Miniatura extends StatefulWidget {
  const _Miniatura({super.key, required this.foto});

  final FotoDeVerificacion foto;

  @override
  State<_Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<_Miniatura> {
  late ImageProvider _imagen = _crear();

  ImageProvider _crear() =>
      ResizeImage(MemoryImage(widget.foto.bytes), width: 480);

  @override
  void didUpdateWidget(_Miniatura anterior) {
    super.didUpdateWidget(anterior);
    if (identical(anterior.foto, widget.foto)) return;
    unawaited(_imagen.evict());
    _imagen = _crear();
  }

  @override
  void dispose() {
    unawaited(_imagen.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: textos.fotoLista(nombreDeFoto(textos, widget.foto.tipo)),
      child: ExcludeSemantics(
        child: stack([
          Image(
            image: _imagen,
            height: 120,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox(height: 120),
          ),
          sMut(
            textos.fotoLista(nombreDeFoto(textos, widget.foto.tipo)),
            a: TextAlign.center,
          ),
        ], gap: 4),
      ),
    );
  }
}
