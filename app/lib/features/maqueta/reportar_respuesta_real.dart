import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/reportes/reportes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Reportar respuesta» de una respuesta del asistente (spec 042, IA-R1): abre
/// una hoja con los motivos y un comentario opcional, y envía el texto que se
/// mostró con la función que lo generó. No hay persona reportada ni cambia la
/// conversación.
class BotonReportarRespuesta extends StatelessWidget {
  const BotonReportarRespuesta({
    super.key,
    required this.texto,
    required this.funcion,
  });

  /// Lo que la persona ve de la respuesta (de 1 a 4000 caracteres).
  final String texto;
  final FuncionDelAsistente funcion;

  @override
  Widget build(BuildContext context) {
    if (texto.trim().isEmpty) return const SizedBox.shrink();
    return BtnK(
      AppLocalizations.of(context).reporteRespuestaBoton,
      () => unawaited(
        hoja<void>(
          context,
          (_, _) => _HojaDeReporte(texto: texto, funcion: funcion),
        ),
      ),
      kind: Bk.ghost,
      sm: true,
      icon: 'flag',
    );
  }
}

String _rotulo(AppLocalizations t, MotivoDeRespuesta motivo) =>
    switch (motivo) {
      MotivoDeRespuesta.ofensiva => t.reporteRespuestaOfensiva,
      MotivoDeRespuesta.peligrosa => t.reporteRespuestaPeligrosa,
      MotivoDeRespuesta.incorrecta => t.reporteRespuestaIncorrecta,
      MotivoDeRespuesta.otro => t.reporteRespuestaOtro,
    };

class _HojaDeReporte extends ConsumerStatefulWidget {
  const _HojaDeReporte({required this.texto, required this.funcion});

  final String texto;
  final FuncionDelAsistente funcion;

  @override
  ConsumerState<_HojaDeReporte> createState() => _HojaDeReporteState();
}

class _HojaDeReporteState extends ConsumerState<_HojaDeReporte> {
  final _comentario = TextEditingController();
  MotivoDeRespuesta? _motivo;
  bool _enviando = false;
  String? _error;

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  /// Un error deja intacto lo elegido y lo escrito (spec 033, CA-12).
  Future<void> _enviar() async {
    final motivo = _motivo;
    if (_enviando || motivo == null) return;
    final textos = AppLocalizations.of(context);
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await ref
          .read(reportesRepositoryProvider)
          .crearDeRespuesta(
            NuevoReporteDeRespuesta(
              texto: widget.texto,
              funcion: widget.funcion,
              motivo: motivo,
              comentario: _comentario.text,
            ),
          );
    } on Failure catch (falla) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = mensajeDeError(textos, falla);
      });
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    maq.toast(textos.reporteRespuestaGracias);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return stack([
      sheetH(context, textos.reporteRespuestaTitulo),
      labT(textos.reporteRespuestaQue),
      for (final motivo in MotivoDeRespuesta.values)
        ChoiceK(
          on: _motivo == motivo,
          minH: 58,
          onTap: () => setState(() => _motivo = motivo),
          title: _rotulo(textos, motivo),
        ),
      FieldK(
        label: textos.reporteRespuestaComentario,
        c: _comentario,
        lines: 3,
        maxLen: NuevoReporteDeRespuesta.largoMaximoComentario,
      ),
      if (_error case final error?) NoteK('red', 'help', error),
      BtnK(
        _enviando ? textos.visitaEnviando : textos.reporteRespuestaEnviar,
        _motivo != null && !_enviando ? _enviar : null,
        kind: Bk.danger,
      ),
    ], gap: 10);
  }
}
