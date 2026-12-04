import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/enlaces/enlaces.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/maqueta/bandeja_trabajo_real.dart';
import 'package:app/features/maqueta/disponible_hoy_real.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/visita_acciones_reales.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart' show PgTab;
import 'package:app/features/maqueta/pantallas_tecnico.dart'
    show TrabajoMaqueta;
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// La pestaña «Trabajo»: con sesión y API, las visitas reales del técnico y sin
/// datos de ejemplo; sin ellas, la pantalla de la maqueta (spec 045).
class TrabajoSegunSesion extends ConsumerWidget {
  const TrabajoSegunSesion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(solicitudesRealesActivasProvider)) {
      return const TrabajoMaqueta();
    }
    return const _TrabajoReal();
  }
}

/// Se actualiza al deslizar hacia abajo y al volver a la app.
class _TrabajoReal extends ConsumerStatefulWidget {
  const _TrabajoReal();

  @override
  ConsumerState<_TrabajoReal> createState() => _TrabajoRealState();
}

class _TrabajoRealState extends ConsumerState<_TrabajoReal> {
  late final AppLifecycleListener _regreso;

  @override
  void initState() {
    super.initState();
    _regreso = AppLifecycleListener(onResume: _invalidar);
  }

  @override
  void dispose() {
    _regreso.dispose();
    super.dispose();
  }

  void _invalidar() {
    ref
      ..invalidate(resumenTrabajoProvider)
      ..invalidate(solicitudesRecibidasProvider);
  }

  Future<void> _actualizar() async {
    _invalidar();
    try {
      await Future.wait<Object?>([
        ref.read(resumenTrabajoProvider.future),
        ref.read(solicitudesRecibidasProvider.future),
      ]);
    } on Exception {
      // La bandeja y el resumen muestran su propio estado.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final estado = ref.watch(resumenTrabajoProvider);
    ref.listen(resumenTrabajoProvider, (_, siguiente) {
      if (siguiente.error is SinPerfilTecnicoFailure) {
        context.go(Rutas.inicio);
      }
    });
    if (estado.error is SinPerfilTecnicoFailure) {
      return PgTab(title: t.tabTrabajo, body: const SizedBox.shrink());
    }
    final resumen = estado.isLoading ? null : estado.asData?.value;
    return PgTab(
      title: t.tabTrabajo,
      onRefresh: _actualizar,
      body: stack([
        if (estado.isLoading)
          sMut(t.trabajoDisponibleCargando)
        else if (estado.error case final error?)
          stack([
            NoteK('red', 'help', _mensajeDeResumen(t, error)),
            BtnK(
              t.opinionesReintentar,
              () => ref.invalidate(resumenTrabajoProvider),
              kind: Bk.sec,
            ),
          ], gap: 8)
        else
          DisponibleHoyReal(disponibilidad: _disponibilidadDelResumen),
        if (resumen case final datos?) ...[
          if (datos.verificacion != 'verificada') ...[
            NoteK('amber', 'shield', t.trabajoVerificacionPendiente),
            TextButton(
              onPressed: () => context.push(RT.verif),
              child: Text(t.trabajoVerificacion),
            ),
          ],
          h2(t.trabajoProximasVisitas),
          if (datos.visitas.isEmpty) ...[
            sMut(t.trabajoVisitasVacio),
            BtnK(
              t.opinionesReintentar,
              () => ref.invalidate(resumenTrabajoProvider),
              kind: Bk.ghost,
              sm: true,
            ),
          ],
          for (final visita in datos.visitas) _TarjetaVisita(visita),
        ],
        const SolicitudesNuevasReal(),
        if (resumen case final datos?) ...[
          h2(t.cotizarEnviadas),
          if (datos.cotizaciones.isEmpty) sMut(t.trabajoEnviadasVacio),
          for (final c in datos.cotizaciones) _TarjetaCotizacion(c),
          _Terminadas(datos.terminadas),
          h2(t.trabajoResumenTitulo),
          if (datos.nivel case final nivel?) sMut(t.reputacionNivel(nivel)),
          sMut(t.trabajoTrabajosTerminados(datos.trabajosTerminados)),
          if (datos.calificacion case final nota?)
            sMut(t.trabajoCalificacion(nota)),
        ],
        GroupK([
          if (resumen?.verificacion == 'verificada')
            LiK(
              'shield',
              t.trabajoVerificacion,
              onTap: () => context.push(RT.verif),
            ),
          LiK(
            'award',
            t.trabajoReputacion,
            onTap: () => context.push(RT.reputacion),
          ),
        ]),
      ], gap: 16),
    );
  }
}

final _disponibilidadDelResumen = Provider.autoDispose<AsyncValue<bool>>(
  (ref) => ref.watch(resumenTrabajoProvider).whenData((r) => r.disponibleHoy),
);

class _TarjetaVisita extends ConsumerWidget {
  const _TarjetaVisita(this.visita);

  final VisitaProxima visita;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final direccion = visita.direccion;
    return CardK(
      child: stack([
        T(
          '${MaterialLocalizations.of(context).formatMediumDate(visita.dia)} · ${visita.hora}',
        ),
        sMut(
          '${t.agendaModalidad(visita.modalidad)} · ${t.agendaEstado(visita.estado)}',
        ),
        sMut(visita.colonia),
        if (direccion != null) sMut(direccion),
        if (visita.precio case final precio?)
          sMut(t.cotizarMonto(precio))
        else
          sMut(t.cotizarTope(visita.tope)),
        if (direccion != null && visita.modalidad == 'domicilio')
          BtnK(t.visitaComoLlegar, () async {
            final abierto = await ref
                .read(abridorDeEnlacesProvider)
                .abrir(Enlaces.mapa(direccion));
            if (!abierto && context.mounted) maq.toast(t.visitaSinMapas);
          }, kind: Bk.ghost),
        if (visita.estado == 'confirmada') ...[
          // Por qué todavía no sale el botón para validar el código.
          if (!visita.puedeLlegar) sMut(_porQueNoLlega(t, visita)),
          if (visita.puedeLlegar)
            BtnK(
              t.trabajoYaLlegue,
              () => context.push(RT.iniciar(visita.id)),
              kind: Bk.sec,
            ),
          BtnK(
            t.visitaAusenteBoton,
            () => hojaClienteAusente(context, visita.id),
            kind: Bk.ghost,
            sm: true,
          ),
        ],
        if (visita.estado == 'en_curso')
          BtnK(t.visitaTerminarBoton, () => context.push(RT.cerrar(visita.id))),
      ], gap: 4),
    );
  }
}

/// El servidor solo permite validar el código a domicilio y desde las 00:00
/// del día de la cita hasta que el código vence.
String _porQueNoLlega(AppLocalizations t, VisitaProxima visita) {
  if (visita.modalidad == 'taller') return t.visitaSinCodigoTaller;
  final ahora = DateTime.now();
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final dia = DateTime(visita.dia.year, visita.dia.month, visita.dia.day);
  return dia.isAfter(hoy) ? t.visitaCodigoElDia : t.visitaCodigoNoDisponible;
}

class _TarjetaCotizacion extends StatelessWidget {
  const _TarjetaCotizacion(this.cotizacion);

  final CotizacionEnviada cotizacion;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final c = cotizacion;
    final motivo = switch (c.motivoRechazo) {
      'request_cancelled' => t.trabajoCanceladaPorCliente,
      'request_expired' => t.solicitudEstadoVencida,
      _ => null,
    };
    final precio = switch ((c.precioMin, c.precioMax)) {
      (final int min, final int max) => t.cotizarRango(min, max),
      _ => t.cotizarMonto(c.precio ?? c.tope),
    };
    return CardK(
      child: stack([
        bT(c.oficio),
        sMut(
          MaterialLocalizations.of(context)
              .formatMediumDate(c.enviadaEn.toLocal()),
        ),
        sMut('${t.cotizarTipo(c.tipoPrecio)} · $precio'),
        sMut(t.cotizarEstado(c.estado)),
        if (motivo != null) sMut(motivo),
      ], gap: 4),
    );
  }
}

class _Terminadas extends ConsumerStatefulWidget {
  const _Terminadas(this.pagina);

  final PaginaTerminadas pagina;

  @override
  ConsumerState<_Terminadas> createState() => _TerminadasState();
}

class _TerminadasState extends ConsumerState<_Terminadas> {
  bool _cargando = false;
  Failure? _error;

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final error = await ref
        .read(resumenTrabajoProvider.notifier)
        .cargarTerminadas();
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: h2(t.trabajoTerminadasTitulo),
        children: [
          if (widget.pagina.items.isEmpty) sMut(t.trabajoTerminadasVacio),
          for (final trabajo in widget.pagina.items)
            CardK(
              child: stack([
                bT(trabajo.oficio),
                sMut(
                  MaterialLocalizations.of(context)
                      .formatMediumDate(trabajo.fecha.toLocal()),
                ),
                if (trabajo.precio case final precio?)
                  sMut(t.cotizarMonto(precio)),
                if (trabajo.calificacion case final nota?)
                  sMut(t.trabajoCalificacion(nota)),
              ], gap: 4),
            ),
          if (_error case final error?) sMut(_mensajeDeResumen(t, error)),
          if (widget.pagina.siguiente != null)
            BtnK(
              _cargando
                  ? t.trabajoCargandoMas
                  : (_error == null
                        ? t.trabajoCargarMas
                        : t.opinionesReintentar),
              _cargar,
              busy: _cargando,
              kind: Bk.ghost,
            ),
        ],
      ),
    );
  }
}

String _mensajeDeResumen(AppLocalizations t, Object error) => switch (error) {
  ServicioNoDisponibleFailure(respuestaServidor: true) =>
    t.trabajoErrorServidor,
  ServicioNoDisponibleFailure() => t.trabajoSinConexion,
  DemasiadosIntentosFailure(espera: final espera?) => t.trabajoEspera(
    (espera.inMilliseconds / 1000).ceil(),
  ),
  _ => mensajeDeError(t, error),
};
