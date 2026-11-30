import 'dart:async';

import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/falla_de_lista.dart';
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart';
import 'package:app/features/maqueta/pantallas_solicitud.dart';
import 'package:app/features/maqueta/permiso_fotos_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/maqueta/visita_acciones_reales.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// La parte de Actividad con datos del servidor (spec 020): tarjetas según el
/// estado, último mensaje, páginas y errores.

/// Tarjeta de una solicitud real: etiqueta y acción según su estado (spec 020,
/// CA-03). [principal] resalta la primera «Ver y elegir».
Widget tarjetaReal(BuildContext context, Job j, {required bool principal}) {
  final t = AppLocalizations.of(context);
  final estado = j.estadoServidor ?? act.EstadoSolicitud.desconocido;
  final taller = cats[j.cat]!.taller;
  final accion = act.accionPrincipalDe(
    estado,
    totalCotizaciones: j.nQuotes,
    tieneVisita: j.visitaId != null,
  );
  final (texto, ruta) = switch (accion) {
    act.AccionPrincipal.verYElegir => (
      t.actividadVerYElegir,
      RM.comparar(j.id),
    ),
    act.AccionPrincipal.verVisita => (
      t.actividadVerVisita,
      taller ? RM.cita(j.id) : RM.visita(j.id),
    ),
    act.AccionPrincipal.verDetalle => (
      t.actividadVerDetalle,
      RM.comparar(j.id),
    ),
    act.AccionPrincipal.pedirDeNuevo => (
      t.solicitudVolverAPedir,
      RM.comparar(j.id),
    ),
  };
  final boton = Consumer(
    builder: (context, ref, _) => BtnK(
      texto,
      () async {
        if (accion == act.AccionPrincipal.pedirDeNuevo) {
          try {
            final solicitud = await ref
                .read(act.solicitudesRealesRepositoryProvider)
                .obtener(j.id);
            if (!context.mounted || ModalRoute.isCurrentOf(context) == false) {
              return;
            }
            if (volverAPedir(context, ref, solicitud)) return;
          } on Exception {
            // El detalle muestra el error de carga.
          }
        }
        if (context.mounted) unawaited(context.push(ruta));
      },
      kind: principal && accion == act.AccionPrincipal.verYElegir
          ? Bk.pri
          : Bk.sec,
      sm: true,
    ),
  );
  final visitaId = j.visitaId;
  final terminada =
      estado == act.EstadoSolicitud.terminada ||
      estado == act.EstadoSolicitud.calificada;
  return marcoDeTarjeta(
    context,
    j,
    pill: _etiqueta(t, estado, j.nQuotes, taller: taller),
    det: _detalle(j, estado),
    chat: MensajeDeServicio(solicitudId: j.id),
    action: stack([
      if (estado == act.EstadoSolicitud.enviada) widenBlock(context, j),
      boton,
      if (terminada && visitaId != null) ...[
        if (j.porCalificar)
          BtnK(
            t.opinionesCalificarBoton,
            () => context.push(RM.calificar(j.id)),
            kind: Bk.sec,
            sm: true,
          ),
        BotonNoTerminadoReal(visitaId: visitaId),
        BotonPermisoFotosReal(visitaId: visitaId),
      ],
    ], gap: 10),
  );
}

Widget _etiqueta(
  AppLocalizations t,
  act.EstadoSolicitud estado,
  int cotizaciones, {
  required bool taller,
}) => switch (estado) {
  act.EstadoSolicitud.enviada => const Pill(
    'Esperando cotizaciones',
    kind: 'amber',
    icon: 'clock',
  ),
  act.EstadoSolicitud.cotizando => Pill(
    cotizaciones > 0
        ? t.actividadCotizacionesListas(cotizaciones)
        : t.solicitudEstadoCotizando,
    kind: 'amber',
    icon: 'bell',
  ),
  act.EstadoSolicitud.citaConfirmada => Pill(
    taller ? 'Cita confirmada' : 'Visita confirmada',
    kind: 'green',
    icon: 'check',
  ),
  act.EstadoSolicitud.terminada => const Pill('Terminado', kind: 'gray'),
  act.EstadoSolicitud.calificada => Pill(t.actividadCalificada, kind: 'gray'),
  act.EstadoSolicitud.cancelada => Pill(
    t.solicitudEstadoCancelada,
    kind: 'gray',
  ),
  act.EstadoSolicitud.vencida => Pill(
    t.solicitudEstadoVencida,
    kind: 'gray',
    icon: 'clock',
  ),
  act.EstadoSolicitud.desconocido => Pill(
    t.solicitudEstadoEnProceso,
    kind: 'gray',
  ),
};

Widget _detalle(Job j, act.EstadoSolicitud estado) => switch (estado) {
  act.EstadoSolicitud.enviada => sMut('Te avisamos en cuanto lleguen.'),
  act.EstadoSolicitud.cotizando ||
  act.EstadoSolicitud.desconocido => sMut(j.pref),
  act.EstadoSolicitud.citaConfirmada => sMut('Toca para ver los detalles.'),
  act.EstadoSolicitud.cancelada ||
  act.EstadoSolicitud.vencida => sMut(j.cancelNote),
  act.EstadoSolicitud.terminada ||
  act.EstadoSolicitud.calificada => const SizedBox.shrink(),
};

/// El último mensaje del servicio, en una línea, con sus no leídos (spec 020,
/// CA-04). Sin mensajes no ocupa lugar.
class MensajeDeServicio extends ConsumerWidget {
  const MensajeDeServicio({required this.solicitudId, super.key});

  final String solicitudId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(mensajesPorSolicitudProvider).value?[solicitudId];
    if (m == null) return const SizedBox.shrink();
    final k = kc(context);
    final sinLeer = m.noLeidos > 0;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await context.push(Rutas.conversacion(m.conversacionId));
        if (context.mounted) {
          unawaited(ref.read(globoProvider.notifier).actualizar());
          ref.invalidate(mensajesPorSolicitudProvider);
        }
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: k.surface2,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          spacing: 8,
          children: [
            Icon(icn('chat'), size: 18, color: k.mut),
            Expanded(
              child: Text(
                '${m.nombre}: ${m.ultimo.texto}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  fontWeight: sinLeer ? FontWeight.w900 : FontWeight.w700,
                  color: sinLeer ? k.ink : k.mut,
                ),
              ),
            ),
            if (sinLeer)
              Semantics(
                label: AppLocalizations.of(context)
                    .conversacionesNoLeidos(m.noLeidos),
                excludeSemantics: true,
                child: Pill('${m.noLeidos}', bg: k.red, fg: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

/// Aviso de que los mensajes no llegaron; las tarjetas siguen (spec 020, §4:
/// cada lista tiene su estado de carga y error).
class AvisoDeMensajes extends ConsumerWidget {
  const AvisoDeMensajes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mensajes = ref.watch(mensajesPorSolicitudProvider);
    if (!mensajes.hasError || mensajes.isLoading) {
      return const SizedBox.shrink();
    }
    final t = AppLocalizations.of(context);
    return stack([
      sMut(t.actividadMensajesError),
      BtnK(
        t.actividadMensajesReintentar,
        () => ref.invalidate(mensajesPorSolicitudProvider),
        kind: Bk.sec,
        sm: true,
      ),
    ], gap: 8);
  }
}

/// Las solicitudes no llegaron: aviso según la falla y «Reintentar», sin
/// repetir sola ni mostrar ejemplos (spec 020, CA-15).
class ErrorDeSolicitudes extends ConsumerWidget {
  const ErrorDeSolicitudes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final falla = ref.watch(act.solicitudesRealesControllerProvider).error;
    return CardK(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: stack([
              T(
                'No pudimos cargar tus solicitudes.',
                size: 14,
                w: FontWeight.w800,
                color: kc(context).red,
              ),
              sMut(textoDeFallaDeLista(AppLocalizations.of(context), falla)),
            ], gap: 4),
          ),
          BtnK(
            'Reintentar',
            () => maq.reintentarSolicitudes?.call(),
            kind: Bk.sec,
            sm: true,
            auto: true,
          ),
        ],
      ),
    );
  }
}

/// Pie de la lista: «Cargar más», el avance o la falla de la página siguiente
/// (spec 020, CA-06 y CA-15).
class PieDeActividad extends ConsumerWidget {
  const PieDeActividad({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(act.solicitudesRealesControllerProvider);
    final control = ref.read(act.solicitudesRealesControllerProvider.notifier);
    if (control.cargandoMas) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!control.hayMas) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    final falla = control.fallaAlCargarMas;
    return stack([
      if (falla != null) sMut(textoDeFallaDeLista(t, falla)),
      BtnK(
        falla == null ? t.actividadCargarMas : t.busquedaReintentar,
        () => unawaited(control.cargarMas()),
        kind: Bk.sec,
        sm: true,
      ),
    ], gap: 8);
  }
}

/// Pide la página siguiente al llegar al final de la lista. Tras una falla no
/// insiste solo: queda el botón (spec 020, CA-15).
class AlLlegarAlFinal extends ConsumerWidget {
  const AlLlegarAlFinal({required this.child, super.key});

  final Widget child;

  /// A esta distancia del final ya se pide lo que sigue.
  static const _margen = 200.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NotificationListener<ScrollUpdateNotification>(
        onNotification: (aviso) {
          if (!ref.read(act.solicitudesRealesActivasProvider) ||
              aviso.metrics.axis != Axis.vertical ||
              aviso.metrics.extentAfter > _margen) {
            return false;
          }
          final control = ref.read(
            act.solicitudesRealesControllerProvider.notifier,
          );
          if (control.fallaAlCargarMas == null) unawaited(control.cargarMas());
          return false;
        },
        child: child,
      );
}
