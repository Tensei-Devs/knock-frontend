import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/cuenta/cuenta.dart' show EliminacionRepository;
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Dejar de ser técnico» (spec 036, PRO-A1 y PRO-A2): lo que pasa, la
/// confirmación escrita `ELIMINAR` y la llamada. [alTerminar] se ejecuta cuando
/// la cuenta ya quedó como de cliente (cierra la hoja que lo contiene).
class DejarDeSerTecnicoReal extends ConsumerStatefulWidget {
  const DejarDeSerTecnicoReal({super.key, this.alTerminar});

  final VoidCallback? alTerminar;

  @override
  ConsumerState<DejarDeSerTecnicoReal> createState() =>
      _DejarDeSerTecnicoRealState();
}

class _DejarDeSerTecnicoRealState extends ConsumerState<DejarDeSerTecnicoReal> {
  final _confirmacion = TextEditingController();
  bool _ocupado = false;
  String? _error;

  @override
  void dispose() {
    _confirmacion.dispose();
    super.dispose();
  }

  bool get _listo =>
      !_ocupado &&
      _confirmacion.text.trim() == EliminacionRepository.confirmacion;

  Future<void> _dejar() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _ocupado = true;
      _error = null;
    });
    final falla = await ref.read(dejarDeSerTecnicoProvider)();
    if (!mounted) return;
    if (falla == null) {
      maq.toast(l.tecnicoDejarListo);
      widget.alTerminar?.call();
      return;
    }
    setState(() {
      _ocupado = false;
      _error = falla is ConflictoFailure
          ? l.tecnicoDejarNoPermitido
          : mensajeDeError(l, falla);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    return stack([
      h2(l.tecnicoDejarPregunta),
      NoteK('amber', 'eye', l.tecnicoDejarOculta),
      NoteK('amber', 'clock', l.tecnicoDejarCotizaciones),
      NoteK('blue', 'user', l.tecnicoDejarConserva),
      FieldK(
        label: l.tecnicoDejarEscribe,
        c: _confirmacion,
        onChanged: (_) => setState(() {}),
      ),
      if (error != null)
        Semantics(liveRegion: true, child: NoteK('red', 'help', error)),
      if (_ocupado) sMut(l.cuentaEliminarEnviando),
      BtnK(
        l.tecnicoDejarBoton,
        _listo ? () => unawaited(_dejar()) : null,
        kind: Bk.danger,
      ),
      BtnK(l.tecnicoDejarMejorNo, widget.alTerminar, kind: Bk.ghost),
    ]);
  }
}
