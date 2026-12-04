import 'dart:async';

import 'package:app/core/config/notificaciones_push.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/notificaciones/permiso_notificaciones.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/bandeja_avisos/bandeja_avisos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

void _avisarFalla(BuildContext context, Failure? falla) {
  if (falla == null || !context.mounted) return;
  final t = AppLocalizations.of(context);
  maq.toast(
    falla is NoEncontradoFailure
        ? t.avisosBandejaNoDisponible
        : mensajeDeError(t, falla),
  );
}

/// Nombre y explicación de cada tipo que conoce la app.
({String titulo, String detalle}) textoDeTipo(
  AppLocalizations t,
  String tipo,
) => switch (tipo) {
  'cotizaciones' => (
    titulo: t.avisosTipoCotizaciones,
    detalle: t.avisosTipoCotizacionesDetalle,
  ),
  'mensajes' => (
    titulo: t.avisosTipoMensajes,
    detalle: t.avisosTipoMensajesDetalle,
  ),
  'visitas' => (
    titulo: t.avisosTipoVisitas,
    detalle: t.avisosTipoVisitasDetalle,
  ),
  'solicitudes' => (
    titulo: t.avisosTipoSolicitudes,
    detalle: t.avisosTipoSolicitudesDetalle,
  ),
  'opiniones' => (
    titulo: t.avisosTipoOpiniones,
    detalle: t.avisosTipoOpinionesDetalle,
  ),
  'verificaciones' => (
    titulo: t.avisosTipoVerificaciones,
    detalle: t.avisosTipoVerificacionesDetalle,
  ),
  'seguridad' => (
    titulo: t.avisosTipoSeguridad,
    detalle: t.avisosTipoSeguridadDetalle,
  ),
  'promociones' => (
    titulo: t.avisosTipoPromociones,
    detalle: t.avisosTipoPromocionesDetalle,
  ),
  _ => (titulo: t.avisosTipoOtros, detalle: t.avisosTipoOtrosDetalle),
};

/// A dónde lleva tocar un aviso de la bandeja según su [pantalla]; `null` si no
/// lleva a ningún lado (spec 034, AVI-A1, AVI-A3 y CA-E02): `opinion` abre la
/// reputación del técnico y `visita`, la visita [visitaId]; el técnico, que no
/// tiene pantalla de la visita, abre Trabajo.
String? destinoDeAvisoEnBandeja(
  String? pantalla, {
  String? visitaId,
  String? comoRol,
}) => switch (pantalla) {
  pantallaOpinion => RT.reputacion,
  pantallaVisita when visitaId != null =>
    comoRol == 'tecnico' ? Rutas.trabajo : Rutas.visita(visitaId),
  _ => null,
};

/// Icono de los avisos que lo tienen; el resto se muestra sin él. Un aviso de
/// visita de la categoría `seguridad` es el de la visita bloqueada.
String? iconoDeAvisoEnBandeja(String tipo, String? pantalla) =>
    switch (pantalla) {
      pantallaOpinion => 'star',
      pantallaVisita => tipo == 'seguridad' ? 'lock' : 'clock',
      pantallaInicio => 'user',
      _ => null,
    };

/// Las pantallas de la maqueta van encima, para poder volver. La visita y
/// Trabajo viven en las pestañas: apilarlas sobre «Avisos» repite la página de
/// las pestañas y rompe el navegador, así que se va a ellas.
void _abrir(BuildContext context, String destino) {
  if (destino == RT.reputacion) {
    unawaited(context.push(destino));
  } else {
    context.go(destino);
  }
}

String? _destino(AvisoEnBandeja a) => destinoDeAvisoEnBandeja(
  a.pantalla,
  visitaId: a.visitaId,
  comoRol: a.comoRol,
);

/// Carga, error con Reintentar y datos (CA-13 y CA-17).
Widget _estados<D>(
  BuildContext context,
  AsyncValue<D> estado, {
  required String cargando,
  required String error,
  required VoidCallback reintentar,
  required Widget Function(D) datos,
}) => estado.when(
  loading: () => sMut(cargando),
  error: (_, _) => stack([
    NoteK('red', 'help', error),
    BtnK(
      AppLocalizations.of(context).busquedaReintentar,
      reintentar,
      kind: Bk.sec,
    ),
  ], gap: 12),
  data: datos,
);

/// La bandeja de «Avisos» con datos reales (spec 034, backend 044). Tocar un
/// aviso lo marca como leído y, si tiene destino, lo abre.
class AvisosReales extends ConsumerWidget {
  const AvisosReales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final control = ref.read(bandejaAvisosControllerProvider.notifier);
    final t = AppLocalizations.of(context);
    return _estados(
      context,
      ref.watch(bandejaAvisosControllerProvider),
      cargando: t.avisosBandejaCargando,
      error: t.avisosBandejaError,
      reintentar: control.reintentar,
      datos: (pagina) => stack([
        if (pagina.items.isEmpty)
          SizedBox(
            height: 360,
            child: emptyK(
              'bell',
              t.avisosBandejaVaciaTitulo,
              t.avisosBandejaVaciaDetalle,
            ),
          )
        else ...[
          if (pagina.items.any((a) => !a.leido))
            LinkK(t.avisosBandejaMarcarLeidos, () async {
              final falla = await control.marcarTodos();
              if (context.mounted) _avisarFalla(context, falla);
            }),
          GroupK([
            for (final a in pagina.items)
              _Fila(
                a,
                alTocar: a.leido && _destino(a) == null
                    ? null
                    : () async {
                        if (!a.leido) {
                          final falla = await control.marcarLeido(a.id);
                          if (context.mounted) _avisarFalla(context, falla);
                        }
                        final destino = _destino(a);
                        if (destino != null && context.mounted) {
                          _abrir(context, destino);
                        }
                      },
              ),
          ]),
        ],
        if (pagina.siguiente != null)
          BtnK(t.bloqueosVerMas, () async {
            final falla = await control.cargarMas();
            if (context.mounted) _avisarFalla(context, falla);
          }, kind: Bk.ghost),
      ], gap: 12),
    );
  }
}

class _Fila extends ConsumerWidget {
  const _Fila(this.aviso, {required this.alTocar});

  final AvisoEnBandeja aviso;
  final VoidCallback? alTocar;

  /// «No fui yo» (spec 029, SEL-A3): un 404 o un 409 muestran el mensaje del
  /// catálogo y no cambian nada.
  Future<void> _rechazar(
    BuildContext context,
    WidgetRef ref,
    String caso,
  ) async {
    final t = AppLocalizations.of(context);
    try {
      await ref.read(recuperacionesRepositoryProvider).rechazar(caso);
      maq.toast(t.avisoRecuperacionRechazada);
    } on Failure catch (falla) {
      maq.toast(mensajeDeError(t, falla));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: alTocar,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          if (iconoDeAvisoEnBandeja(aviso.tipo, aviso.pantalla)
              case final icono?)
            ExcludeSemantics(child: Icon(icn(icono), color: kc(context).mut)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                T(aviso.titulo, w: FontWeight.w800),
                sMut(aviso.texto, size: 13.5),
                if (aviso.recursoId case final caso?)
                  BtnK(
                    AppLocalizations.of(context).avisoNoFuiYo,
                    () => unawaited(_rechazar(context, ref, caso)),
                    kind: Bk.sec,
                    sm: true,
                  ),
              ],
            ),
          ),
          if (!aviso.leido)
            Pill(
              AppLocalizations.of(context).avisosBandejaNuevo,
              kind: 'amber',
            ),
        ],
      ),
    ),
  );
}

/// «Qué avisos recibir» con datos reales: los interruptores y cuáles se pueden
/// apagar los dice el servidor. Con las notificaciones push encendidas
/// (interruptor `NOTIFICACIONES_PUSH`, spec 012) muestra también el permiso
/// del teléfono, que al concederse registra el dispositivo.
class PreferenciasDeAvisosReales extends ConsumerWidget {
  const PreferenciasDeAvisosReales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final control = ref.read(preferenciasDeAvisosControllerProvider.notifier);
    final push = ref.watch(notificacionesPushActivasProvider);
    final t = AppLocalizations.of(context);
    return _estados(
      context,
      ref.watch(preferenciasDeAvisosControllerProvider),
      cargando: t.avisosPreferenciasCargando,
      error: t.avisosPreferenciasError,
      reintentar: control.reintentar,
      datos: (preferencias) => _conPermiso(
        push: push,
        preferencias: GroupK([
          for (final p in preferencias)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                spacing: 14,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        T(textoDeTipo(t, p.tipo).titulo, w: FontWeight.w800),
                        sMut(
                          p.apagable
                              ? textoDeTipo(t, p.tipo).detalle
                              : t.avisosSiempreActivo,
                          size: 13.5,
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    label: textoDeTipo(t, p.tipo).titulo,
                    toggled: p.activo,
                    child: Sw(
                      on: p.activo,
                      onTap: p.apagable
                          ? () => unawaited(
                              control.cambiar(p.tipo, activo: !p.activo).then((
                                falla,
                              ) {
                                if (context.mounted) {
                                  _avisarFalla(context, falla);
                                }
                              }),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
        ]),
      ),
    );
  }
}

/// El permiso de notificaciones arriba de las preferencias, solo si [push].
Widget _conPermiso({required bool push, required Widget preferencias}) => push
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [const PermisoDeNotificaciones(), preferencias],
      )
    : preferencias;

/// El punto de la campana y el contador de «Avisos». Con sesión y API salen de
/// `GET /avisos/no-leidos/contador`; mientras carga o si falla no se muestra
/// nada. Sin sesión se queda lo de [ejemplo].
class ContadorDeAvisos extends ConsumerWidget {
  const ContadorDeAvisos({
    super.key,
    required this.marca,
    this.ejemplo = const SizedBox.shrink(),
  });

  /// Cómo se dibuja cuando hay avisos sin leer.
  final Widget Function(AvisosSinLeer) marca;
  final Widget ejemplo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(solicitudesRealesActivasProvider)) return ejemplo;
    final sinLeer = ref.watch(avisosSinLeerControllerProvider).value;
    return sinLeer == null || sinLeer.cantidad == 0
        ? const SizedBox.shrink()
        : marca(sinLeer);
  }
}
