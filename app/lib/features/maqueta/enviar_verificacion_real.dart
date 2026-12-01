import 'package:flutter/services.dart';

import 'dart:async';

import 'package:app/core/config/aviso_de_privacidad.dart';
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/features/maqueta/pasos_de_verificacion.dart';
import 'package:app/features/maqueta/textos_de_verificacion.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// El envío de mi verificación (spec 018): consentimiento y CURP, fotos,
/// revisión y envío. Al salir de la pantalla no queda nada.
class EnviarVerificacionReal extends ConsumerWidget {
  const EnviarVerificacionReal({super.key, required this.nivel});

  final NivelDeVerificacion nivel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    if (!ref.watch(envioDeVerificacionDisponibleProvider)) {
      return NoteK('blue', 'help', textos.verificacionEnvioNoDisponible);
    }
    final estado = ref.watch(envioDeVerificacionControllerProvider);
    return stack([
      if (estado.error case final error?)
        Semantics(
          liveRegion: true,
          child: NoteK('red', 'help', textoDeErrorDeEnvio(textos, error)),
        ),
      switch (estado.paso) {
        PasoDeEnvio.consentimiento => _PasoConsentimiento(nivel: nivel),
        PasoDeEnvio.captura => PasoDeCaptura(estado: estado),
        PasoDeEnvio.revision => PasoDeRevision(estado: estado),
        PasoDeEnvio.enviada => stack([
          NoteK('green', 'clock', textos.verificacionEnRevisionDetalle),
          T(textos.verificacionEnRevisionAviso),
          const _BotonVolver(),
        ], gap: 12),
        PasoDeEnvio.cerrado => const _BotonVolver(),
      },
    ], gap: 12);
  }
}

class _BotonVolver extends StatelessWidget {
  const _BotonVolver();

  @override
  Widget build(BuildContext context) => BtnK(
    AppLocalizations.of(context).verificacionVolver,
    () => unawaited(Navigator.of(context).maybePop()),
    kind: Bk.sec,
  );
}

/// Paso 1: la casilla propia, sin marcar, y la CURP.
class _PasoConsentimiento extends ConsumerStatefulWidget {
  const _PasoConsentimiento({required this.nivel});

  final NivelDeVerificacion nivel;

  @override
  ConsumerState<_PasoConsentimiento> createState() => _ConsentimientoState();
}

class _ConsentimientoState extends ConsumerState<_PasoConsentimiento> {
  /// La CURP solo vive aquí hasta continuar; el campo se vacía y se descarta.
  final _curp = TextEditingController();

  @override
  void dispose() {
    _curp
      ..clear()
      ..dispose();
    super.dispose();
  }

  void _continuar() {
    final datos = ref
        .read(consentimientoControllerProvider.notifier)
        .validar(_curp.text);
    if (datos == null) return;
    _curp.clear();
    ref
        .read(envioDeVerificacionControllerProvider.notifier)
        .continuar(widget.nivel, datos.consentimiento, datos.curp);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final estado = ref.watch(consentimientoControllerProvider);
    return stack([
      h2(textos.consentimientoTitulo),
      T(textos.consentimientoDetalle, size: 15),
      SelectionArea(child: NoteK('blue', 'doc', textos.consentimientoAviso)),
      BtnK(
        textos.consentimientoVerAviso,
        () => unawaited(
          ref.read(abridorDeEnlacesProvider).abrir(urlDelAvisoDePrivacidad),
        ),
        kind: Bk.ghost,
      ),
      TextField(
        controller: _curp,
        // Sin sugerencias, autocorrector ni aprendizaje del teclado: la CURP
        // no debe quedar en ningún diccionario.
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        autofillHints: null,
        textCapitalization: TextCapitalization.characters,
        maxLength: 18,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
          LengthLimitingTextInputFormatter(18),
        ],
        decoration: InputDecoration(
          counterText: '',
          labelText: textos.consentimientoCurp,
          errorText: estado.curpInvalida
              ? textos.verificacionCurpInvalida
              : null,
          errorMaxLines: 4,
          border: const OutlineInputBorder(),
        ),
      ),
      Material(
        type: MaterialType.transparency,
        child: CheckboxListTile(
          value: estado.aceptado,
          onChanged: (v) => ref
              .read(consentimientoControllerProvider.notifier)
              .marcar(aceptado: v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: T(textos.consentimientoCasilla, size: 15),
        ),
      ),
      if (!estado.aceptado) sMut(textos.consentimientoFalta),
      BtnK(
        textos.consentimientoContinuar,
        _continuar,
        enabled: estado.aceptado,
      ),
    ], gap: 12);
  }
}
