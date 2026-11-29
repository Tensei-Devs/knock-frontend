import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/lista_paginada_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/reportes/reportes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cuánto dura «Deshacer» después de bloquear (spec 052, CA-05). Es
/// conveniencia: la lista de bloqueados siempre permite desbloquear.
const duracionDeDeshacer = Duration(seconds: 10);

/// El texto de un error al bloquear o deshacer desde el chat (CA-07). Ningún
/// error dice si la conversación o el bloqueo existen.
String textoDeErrorDeChat(
  AppLocalizations t,
  Failure falla, {
  required bool alBloquear,
}) => switch (falla) {
  NoEncontradoFailure() =>
    alBloquear ? t.bloqueoChatNoDisponible : t.bloqueosErrorYaNoBloqueada,
  YaBloqueadoFailure() => t.bloqueosErrorYaBloqueado,
  ServicioNoDisponibleFailure() => t.bloqueoChatErrorServicio,
  _ => mensajeDeError(t, falla),
};

/// «Bloquear» desde el menú del chat (spec 052): confirma, manda **una sola**
/// petición por conversación y ofrece «Deshacer» durante
/// [duracionDeDeshacer]. Con éxito llama a [alBloquear] para releer la
/// conversación; la app no la cierra por su cuenta (CA-05). El `bloqueoId`
/// solo vive en el aviso.
Future<void> bloquearDesdeChat(
  BuildContext context,
  WidgetRef ref, {
  required String conversacionId,
  required VoidCallback alBloquear,
}) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final repositorio = ref.read(bloqueosDeChatRepositoryProvider);
  final resultado = await showDialog<({String? bloqueoId, Failure? falla})>(
    context: context,
    builder: (_) => _Confirmacion(
      bloquear: () => repositorio.bloquearConversacion(conversacionId),
    ),
  );
  if (resultado == null) return;
  ref.invalidate(bloqueosDeChatControllerProvider);
  final bloqueoId = resultado.bloqueoId;
  if (bloqueoId == null) {
    final falla = resultado.falla ?? const ServicioNoDisponibleFailure();
    _avisar(messenger, textoDeErrorDeChat(t, falla, alBloquear: true));
    return;
  }
  alBloquear();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(t.bloqueosBloqueada),
        duration: duracionDeDeshacer,
        // Con acción, Flutter lo deja fijo si no se dice lo contrario.
        persist: false,
        action: SnackBarAction(
          label: t.bloqueosDeshacer,
          onPressed: () =>
              unawaited(_deshacer(messenger, t, ref, repositorio, bloqueoId)),
        ),
      ),
    );
}

Future<void> _deshacer(
  ScaffoldMessengerState messenger,
  AppLocalizations t,
  WidgetRef ref,
  BloqueosDeChatRepository repositorio,
  String bloqueoId,
) async {
  try {
    await repositorio.desbloquearPorId(bloqueoId);
  } on Failure catch (falla) {
    _avisar(messenger, textoDeErrorDeChat(t, falla, alBloquear: false));
    return;
  }
  ref.invalidate(bloqueosDeChatControllerProvider);
  _avisar(messenger, t.bloqueoChatDeshecho);
}

void _avisar(ScaffoldMessengerState messenger, String texto) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(texto)));

/// La confirmación de CA-03. «Sí, bloquear» queda deshabilitado mientras
/// responde el servidor (CA-04); «Cancelar» no llama a nada.
class _Confirmacion extends StatefulWidget {
  const _Confirmacion({required this.bloquear});

  final Future<String> Function() bloquear;

  @override
  State<_Confirmacion> createState() => _ConfirmacionState();
}

class _ConfirmacionState extends State<_Confirmacion> {
  bool _enviando = false;

  Future<void> _confirmar() async {
    if (_enviando) return;
    setState(() => _enviando = true);
    ({String? bloqueoId, Failure? falla}) resultado;
    try {
      resultado = (bloqueoId: await widget.bloquear(), falla: null);
    } on Failure catch (falla) {
      resultado = (bloqueoId: null, falla: falla);
    }
    if (mounted) Navigator.of(context).pop(resultado);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.bloqueosConfirmarBloqueoTitulo),
      content: Text(t.bloqueoChatConfirmarTexto),
      actions: [
        TextButton(
          onPressed: _enviando ? null : () => Navigator.of(context).pop(),
          child: Text(t.bloqueosCancelar),
        ),
        FilledButton(
          onPressed: _enviando ? null : () => unawaited(_confirmar()),
          child: Text(
            _enviando ? t.bloqueosBloqueando : t.bloqueosConfirmarBloqueo,
          ),
        ),
      ],
    );
  }
}

/// La sección «Bloqueadas desde un chat» de «Personas bloqueadas» (CA-09).
/// Cada fila muestra la etiqueta tal cual llega y la fecha; el `bloqueoId`
/// no se muestra.
class BloqueadosDesdeChatReales
    extends ListaPaginadaReal<PaginaBloqueosDeChat> {
  const BloqueadosDesdeChatReales({super.key});

  @override
  TextosDeLista textosDeLista(AppLocalizations t) => (
    titulo: t.bloqueoChatSeccion,
    cargando: t.bloqueosPersonasCargando,
    error: t.bloqueosPersonasError,
    vacio: t.bloqueoChatVacio,
  );

  @override
  AsyncValue<PaginaBloqueosDeChat> observar(WidgetRef ref) =>
      ref.watch(bloqueosDeChatControllerProvider);

  @override
  List<Widget> filas(PaginaBloqueosDeChat pagina) => [
    for (final (i, b) in pagina.items.indexed)
      _FilaDeChat(b, key: ValueKey('bloqueo-de-chat-$i')),
  ];

  @override
  bool hayMas(PaginaBloqueosDeChat pagina) => pagina.siguiente != null;

  @override
  void reintentar(WidgetRef ref) =>
      ref.read(bloqueosDeChatControllerProvider.notifier).reintentar();

  @override
  Future<Failure?> cargarMas(WidgetRef ref) =>
      ref.read(bloqueosDeChatControllerProvider.notifier).cargarMas();
}

class _FilaDeChat extends ConsumerStatefulWidget {
  const _FilaDeChat(this.bloqueo, {super.key});

  final BloqueoDeChat bloqueo;

  @override
  ConsumerState<_FilaDeChat> createState() => _FilaDeChatState();
}

class _FilaDeChatState extends ConsumerState<_FilaDeChat> {
  bool _enviando = false;
  String? _error;

  Future<void> _desbloquear() async {
    if (_enviando) return;
    final t = AppLocalizations.of(context);
    setState(() {
      _enviando = true;
      _error = null;
    });
    final falla = await ref
        .read(bloqueosDeChatControllerProvider.notifier)
        .desbloquear(widget.bloqueo.bloqueoId);
    if (!mounted) return;
    if (falla == null) maq.toast(t.bloqueoChatDeshecho);
    setState(() {
      _enviando = false;
      _error = falla == null
          ? null
          : textoDeErrorDeChat(t, falla, alBloquear: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final fecha = MaterialLocalizations.of(context)
        .formatMediumDate(widget.bloqueo.bloqueadoEn.toLocal());
    return CardK(
      child: stack([
        MergeSemantics(
          child: stack([
            T(widget.bloqueo.etiqueta, w: FontWeight.w900),
            sMut('${t.bloqueosBloqueadaEl} $fecha'),
          ], gap: 4),
        ),
        if (_error case final error?) NoteK('red', 'help', error),
        BtnK(
          _enviando ? t.bloqueosDesbloqueando : t.bloqueosDesbloquear,
          _enviando ? null : _desbloquear,
          kind: Bk.sec,
        ),
      ], gap: 8),
    );
  }
}
