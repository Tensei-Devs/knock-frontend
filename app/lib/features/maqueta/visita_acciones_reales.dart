import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/envio_de_visita.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/visita/visita.dart';
import 'package:app/features/trabajo/trabajo.dart' show resumenTrabajoProvider;
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// «Reprogramar» y «Cancelar» de una visita o cita real (spec 040). Solo se
/// ofrecen en los estados que el servidor acepta; con una propuesta de fecha
/// pendiente no se puede proponer otra: se muestra la propuesta y, si es de la
/// otra parte, se puede aceptar o rechazar.
class AccionesVisitaReal extends ConsumerWidget {
  const AccionesVisitaReal({super.key, required this.visitaId});

  final String visitaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(act.visitaRealProvider(visitaId)).value;
    final textos = AppLocalizations.of(context);
    if (ref.watch(tecnicoAusenteProvider).contains(visitaId)) {
      return NoteK('amber', 'clock', textos.visitaTecnicoAusenteRegistrada);
    }
    final confirmada = v?.estado == act.EstadoVisita.confirmada;
    if (v == null || !(confirmada || v.estado == act.EstadoVisita.enCurso)) {
      return const SizedBox.shrink();
    }
    return stack([
      if (confirmada)
        BtnK(
          textos.visitaTecnicoAusenteBoton,
          () => _hojaTecnicoAusente(context, visitaId),
          kind: Bk.ghost,
          sm: true,
          icon: 'flag',
        ),
      if (v.propuestaReprogramacion case final propuesta?)
        PropuestaDeFechaReal(visitaId: visitaId, propuesta: propuesta)
      else if (v.reprogramacionPendiente)
        NoteK('amber', 'clock', textos.visitaCambioPendiente)
      else if (confirmada)
        BtnK(
          textos.visitaReprogramar,
          () => hojaReprogramarVisita(context, visitaId),
          kind: Bk.sec,
          sm: true,
          icon: 'cal',
        ),
      BtnK(
        textos.visitaCancelar,
        () => hojaCancelarVisita(context, visitaId),
        kind: Bk.ghost,
        sm: true,
        icon: 'x',
      ),
    ], gap: 12);
  }
}

/// La otra fecha propuesta (spec 040, enmienda «responder una
/// reprogramación»). Esta vista es la del cliente: si la propuso el técnico,
/// ofrece «Aceptar» y «Rechazar» (una sola petición); si la propuso el cliente,
/// solo muestra que espera respuesta. Tras responder se vuelve a leer la
/// visita; un 409 (`no_pending_proposal`) avisa que la propuesta ya cerró.
class PropuestaDeFechaReal extends ConsumerStatefulWidget {
  const PropuestaDeFechaReal({
    super.key,
    required this.visitaId,
    required this.propuesta,
  });

  final String visitaId;
  final act.PropuestaDeReprogramacion propuesta;

  @override
  ConsumerState<PropuestaDeFechaReal> createState() =>
      _PropuestaDeFechaRealState();
}

class _PropuestaDeFechaRealState extends ConsumerState<PropuestaDeFechaReal>
    with EnvioDeVisita {
  Future<void> _responder({required bool acepta}) async {
    final textos = AppLocalizations.of(context);
    final contenedor = ProviderScope.containerOf(context, listen: false);
    var cerrada = false;
    final bien = await enviarUnaVez(textos.visitaPropuestaCerrada, () async {
      try {
        await ref
            .read(accionesVisitaRepositoryProvider)
            .responderReprogramacion(widget.visitaId, acepta: acepta);
      } on ConflictoFailure {
        cerrada = true;
      }
    });
    if (!bien) return;
    if (cerrada) maq.toast(textos.visitaPropuestaCerrada);
    contenedor.invalidate(act.visitaRealProvider(widget.visitaId));
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final idioma = Localizations.localeOf(context).toLanguageTag();
    final civil = act.ZonaMexico.horaCivil(widget.propuesta.fechaHora);
    final fecha = DateFormat(
      'EEEE d MMMM',
      idioma,
    ).format(DateTime(civil.year, civil.month, civil.day));
    final hora =
        '${civil.hour.toString().padLeft(2, '0')}:'
        '${civil.minute.toString().padLeft(2, '0')}';
    if (widget.propuesta.propuestaPor == act.ParteDeVisita.cliente) {
      return NoteK(
        'amber',
        'clock',
        textos.visitaPropuestaEnviada(fecha, hora),
      );
    }
    return stack([
      NoteK('amber', 'cal', textos.visitaPropuestaRecibida(fecha, hora)),
      if (errorDeEnvio case final error?) NoteK('red', 'help', error),
      BtnK(
        enviando ? textos.visitaEnviando : textos.visitaPropuestaAceptar,
        enviando ? null : () => _responder(acepta: true),
        icon: 'check',
        sm: true,
      ),
      BtnK(
        textos.visitaPropuestaRechazar,
        enviando ? null : () => _responder(acepta: false),
        kind: Bk.sec,
        sm: true,
      ),
    ], gap: 12);
  }
}

/// «No se terminó» de un trabajo real terminado (VIS-10). El plazo de 7 días y
/// el «una sola vez» los decide el servidor.
class BotonNoTerminadoReal extends StatelessWidget {
  const BotonNoTerminadoReal({super.key, required this.visitaId});

  final String visitaId;

  @override
  Widget build(BuildContext context) => BtnK(
    AppLocalizations.of(context).visitaNoTerminadoBoton,
    () => _hojaNoTerminado(context, visitaId),
    kind: Bk.ghost,
    sm: true,
    icon: 'flag',
  );
}

/// «El cliente no estaba» (VIS-07): el técnico confirma y el servidor decide si
/// está dentro de la ventana de la cita.
void hojaClienteAusente(BuildContext context, String visitaId) {
  final textos = AppLocalizations.of(context);
  _abrir(
    context,
    _HojaDeEnvio(
      titulo: textos.visitaAusenteBoton,
      boton: textos.visitaAusenteConfirmar,
      conflicto: textos.visitaAusenteFueraDeVentana,
      listo: (_) => true,
      contenido: (_, _) => [sMut(textos.visitaAusenteExplicacion)],
      enviar: (ref, _) async {
        await ref
            .read(accionesVisitaRepositoryProvider)
            .clienteAusente(visitaId);
        ref
          ..invalidate(agendaControllerProvider)
          ..invalidate(resumenTrabajoProvider);
        return textos.visitaAusenteRegistrada;
      },
    ),
  );
}

/// «El técnico no se presentó»: el cliente confirma y el servidor decide si está
/// dentro de la ventana de la cita. Tras un rechazo se vuelve a leer la visita.
void _hojaTecnicoAusente(BuildContext context, String visitaId) {
  final textos = AppLocalizations.of(context);
  _abrir(
    context,
    _HojaDeEnvio(
      titulo: textos.visitaTecnicoAusenteBoton,
      boton: textos.visitaTecnicoAusenteConfirmar,
      conflicto: textos.visitaAusenteFueraDeVentana,
      listo: (_) => true,
      contenido: (_, _) => [sMut(textos.visitaTecnicoAusenteExplicacion)],
      enviar: (ref, _) async {
        final contenedor = ProviderScope.containerOf(
          ref.context,
          listen: false,
        );
        try {
          await ref
              .read(accionesVisitaRepositoryProvider)
              .tecnicoAusente(visitaId);
          contenedor.read(tecnicoAusenteProvider.notifier).anotar(visitaId);
        } on ConflictoFailure {
          contenedor.invalidate(act.visitaRealProvider(visitaId));
          rethrow;
        } on NoEncontradoFailure {
          contenedor.invalidate(act.visitaRealProvider(visitaId));
          rethrow;
        }
        contenedor.invalidate(act.visitaRealProvider(visitaId));
        return textos.visitaTecnicoAusenteRegistrada;
      },
    ),
  );
}

/// Cancelar una visita (VIS-06). El cliente vuelve a Actividad; el técnico
/// ([tecnico]) se queda en Trabajo, que vuelve a pedir su agenda (spec 040,
/// D-04). Los motivos del técnico son los que aplican a él.
void hojaCancelarVisita(
  BuildContext context,
  String visitaId, {
  bool tecnico = false,
}) {
  final textos = AppLocalizations.of(context);
  final router = GoRouter.of(context);
  var motivo = '';
  _abrir(
    context,
    _HojaDeEnvio(
      titulo: textos.visitaCancelarTitulo,
      boton: textos.visitaCancelarConfirmar,
      tipo: Bk.danger,
      conflicto: textos.visitaYaCerrada,
      listo: (_) => motivo.isNotEmpty,
      contenido: (_, cambiar) => [
        NoteK('amber', 'clock', textos.visitaCancelarAviso),
        labT(textos.visitaCancelarMotivo),
        chipsWrap([
          for (final m in [
            if (!tecnico) textos.visitaMotivoResuelto,
            textos.visitaMotivoPlanes,
            if (!tecnico) textos.visitaMotivoOtraOpcion,
            textos.visitaMotivoOtro,
          ])
            ChipK(m, on: motivo == m, onTap: () => cambiar(() => motivo = m)),
        ]),
      ],
      enviar: (ref, _) async {
        final r = await ref
            .read(accionesVisitaRepositoryProvider)
            .cancelar(visitaId, motivo);
        _releerVisita(ref, visitaId, tecnico: tecnico);
        return r.tardia ? textos.visitaCanceladaTardia : textos.visitaCancelada;
      },
      despues: tecnico ? null : () => router.go('/actividad'),
    ),
  );
}

/// Proponer otra fecha (VIS-04). La puede proponer cualquiera de las dos
/// partes; con [tecnico] se vuelve a pedir la agenda de Trabajo.
void hojaReprogramarVisita(
  BuildContext context,
  String visitaId, {
  bool tecnico = false,
}) {
  final textos = AppLocalizations.of(context);
  var dia = 1;
  var hora = rsTimes[1];
  DateTime elegida() {
    final base = DateTime.now().add(Duration(days: dia));
    final partes = hora.split(':').map(int.parse).toList();
    return DateTime(base.year, base.month, base.day, partes[0], partes[1]);
  }

  bool aTiempo() =>
      elegida().isAfter(DateTime.now().add(ReglasDeVisita.anticipacionMinima));

  _abrir(
    context,
    _HojaDeEnvio(
      titulo: textos.visitaReprogramar,
      boton: textos.visitaReprogramarEnviar,
      conflicto: textos.visitaNoReprogramable,
      listo: (_) => aTiempo(),
      contenido: (_, cambiar) {
        final opciones = days;
        return [
          sMut(textos.visitaReprogramarExplicacion),
          labT(textos.visitaDia),
          chipsWrap([
            for (var i = 0; i < opciones.length; i++)
              ChipK(
                '${opciones[i].$1} ${opciones[i].$2}',
                on: dia == i,
                onTap: () => cambiar(() => dia = i),
              ),
          ]),
          labT(textos.visitaHora),
          chipsWrap([
            for (final h in rsTimes)
              ChipK(h, on: hora == h, onTap: () => cambiar(() => hora = h)),
          ]),
          if (!aTiempo()) helpT(textos.visitaFechaMuyCercana),
        ];
      },
      enviar: (ref, _) async {
        await ref
            .read(accionesVisitaRepositoryProvider)
            .reprogramar(visitaId, elegida());
        _releerVisita(ref, visitaId, tecnico: tecnico);
        return textos.visitaReprogramacionEnviada;
      },
    ),
  );
}

/// Tras una acción, vuelve a leer la visita (cliente) o la agenda y el resumen
/// de Trabajo (técnico).
void _releerVisita(WidgetRef ref, String visitaId, {required bool tecnico}) {
  if (tecnico) {
    ref
      ..invalidate(agendaControllerProvider)
      ..invalidate(resumenTrabajoProvider);
  } else {
    ref.invalidate(act.visitaRealProvider(visitaId));
  }
}

void _hojaNoTerminado(BuildContext context, String visitaId) {
  final textos = AppLocalizations.of(context);
  _abrir(
    context,
    _HojaDeEnvio(
      titulo: textos.visitaNoTerminadoTitulo,
      boton: textos.visitaNoTerminadoEnviar,
      conflicto: textos.visitaReporteCerrado,
      listo: (campo) =>
          campo.text.trim().length >= ReglasDeVisita.reporteMinimo,
      contenido: (campo, cambiar) => [
        FieldK(
          label: textos.visitaNoTerminadoCampo,
          help: textos.visitaNoTerminadoAyuda,
          c: campo,
          lines: 4,
          maxLen: ReglasDeVisita.reporteMaximo,
          onChanged: (_) => cambiar(() {}),
        ),
      ],
      enviar: (ref, campo) async {
        await ref
            .read(accionesVisitaRepositoryProvider)
            .reportarNoTerminado(visitaId, campo.text.trim());
        return textos.visitaNoTerminadoEnviado;
      },
    ),
  );
}

void _abrir(BuildContext context, Widget contenido) =>
    unawaited(hoja<void>(context, (_, _) => contenido));

/// Una hoja que envía una acción: un envío a la vez, y un error deja intacto
/// lo elegido o escrito.
class _HojaDeEnvio extends ConsumerStatefulWidget {
  const _HojaDeEnvio({
    required this.titulo,
    required this.boton,
    required this.conflicto,
    required this.listo,
    required this.contenido,
    required this.enviar,
    this.tipo = Bk.pri,
    this.despues,
  });

  final String titulo;
  final String boton;

  /// El mensaje del 409 de esta ruta.
  final String conflicto;
  final bool Function(TextEditingController) listo;
  final List<Widget> Function(TextEditingController, StateSetter) contenido;

  /// Hace la llamada y devuelve el aviso de éxito.
  final Future<String> Function(WidgetRef, TextEditingController) enviar;
  final Bk tipo;
  final VoidCallback? despues;

  @override
  ConsumerState<_HojaDeEnvio> createState() => _HojaDeEnvioState();
}

class _HojaDeEnvioState extends ConsumerState<_HojaDeEnvio> with EnvioDeVisita {
  final _campo = TextEditingController();

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    var aviso = '';
    final bien = await enviarUnaVez(
      widget.conflicto,
      () async => aviso = await widget.enviar(ref, _campo),
    );
    if (!bien || !mounted) return;
    Navigator.pop(context);
    maq.reintentarSolicitudes?.call();
    widget.despues?.call();
    maq.toast(aviso);
  }

  @override
  Widget build(BuildContext context) => stack([
    sheetH(context, widget.titulo),
    ...widget.contenido(_campo, setState),
    if (errorDeEnvio case final error?) NoteK('red', 'help', error),
    BtnK(
      enviando ? AppLocalizations.of(context).visitaEnviando : widget.boton,
      !enviando && widget.listo(_campo) ? _enviar : null,
      kind: widget.tipo,
    ),
  ]);
}
