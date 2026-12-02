import 'dart:async';

import 'package:app/features/asistente/asistente.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/reportar_respuesta_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/mensajes/mensajes.dart' show Mensaje;
import 'package:app/features/reportes/reportes.dart' show FuncionDelAsistente;
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lo que se le pide al asistente (spec 042, USO-03): una respuesta breve para
/// el chat. El asistente existente (`POST /asistente/mensaje`) no tiene una
/// operación propia para esto.
const _indicacion =
    'Sugiere una respuesta breve y amable, en una o dos frases, para el '
    'último mensaje de este chat entre un cliente y un técnico:\n';

/// El mensaje al asistente con lo último del chat, dentro de los 1000
/// caracteres que admite. `null` si el chat no tiene mensajes.
String? contextoDeChatParaSugerir(
  List<Mensaje> mensajes, {
  required String rolPropio,
  int maximo = 1000,
}) {
  if (mensajes.isEmpty) return null;
  final lineas = <String>[];
  var largo = _indicacion.length;
  for (final m in mensajes.reversed) {
    final linea =
        '${m.autorRol == rolPropio ? 'Yo' : 'Otra persona'}: '
        '${m.texto.replaceAll(RegExp(r'\s+'), ' ').trim()}';
    if (largo + linea.length + 1 > maximo) {
      // Lo más reciente manda: si ni una línea cabe, se recorta la última.
      if (lineas.isEmpty) {
        lineas.add(linea.substring(0, maximo - largo - 1));
      }
      break;
    }
    lineas.insert(0, linea);
    largo += linea.length + 1;
  }
  return '$_indicacion${lineas.join('\n')}';
}

/// La hoja de «Sugerir respuesta»: pide un turno al asistente con el contexto
/// del chat y ofrece «Usar en el mensaje». Nada se envía: [alUsar] solo pone el
/// texto en el campo.
class SugerirRespuestaReal extends ConsumerStatefulWidget {
  const SugerirRespuestaReal({
    super.key,
    required this.contexto,
    required this.alUsar,
  });

  /// Lo que se manda al asistente; `null` si el chat aún no tiene mensajes.
  final String? contexto;

  /// Recibe el texto sugerido; quien lo usa decide cómo ponerlo en el campo.
  final void Function(String texto) alUsar;

  @override
  ConsumerState<SugerirRespuestaReal> createState() => _SugerirState();
}

class _SugerirState extends ConsumerState<SugerirRespuestaReal> {
  late Future<TurnoAsistente> _turno = _pedir();

  Future<TurnoAsistente> _pedir() {
    final contexto = widget.contexto;
    if (contexto == null) return Future.error(StateError('sin chat'));
    return ref.read(asistenteRepositoryProvider).turno(contexto);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (widget.contexto == null) {
      return stack([h2(t.usoSugerenciaTitulo), sMut(t.usoSugerenciaSinChat)]);
    }
    return stack([
      h2(t.usoSugerenciaTitulo),
      FutureBuilder<TurnoAsistente>(
        future: _turno,
        builder: (context, instantanea) {
          if (instantanea.hasError) {
            return stack([
              NoteK('red', 'help', mensajeDelAsistente(t, instantanea.error!)),
              BtnK(
                t.asistenteReintentar,
                () => setState(() => _turno = _pedir()),
                kind: Bk.sec,
              ),
            ], gap: 12);
          }
          final r = instantanea.data;
          if (r == null) return sMut(t.asistenteCargando);
          return stack([
            NoteK(
              r.deIa ? 'blue' : 'amber',
              r.deIa ? 'sparkle' : 'help',
              r.deIa ? t.asistenteGeneradoPorIa : t.asistenteDePlantilla,
            ),
            if (r.seguridad case final aviso?) NoteK('red', 'flag', aviso),
            CardK(child: Text(r.mensaje)),
            sMut(t.usoSugerenciaNota),
            BtnK(
              t.usoEnMensaje,
              () => widget.alUsar(r.mensaje),
              icon: 'sparkle',
            ),
            BotonReportarRespuesta(
              texto: r.mensaje,
              funcion: FuncionDelAsistente.asistente,
            ),
          ], gap: 10);
        },
      ),
    ], gap: 12);
  }
}
