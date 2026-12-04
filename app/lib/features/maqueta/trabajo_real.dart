import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/enlaces/enlaces.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/maqueta/bandeja_trabajo_real.dart';
import 'package:app/features/maqueta/datos.dart' show cats;
import 'package:app/features/maqueta/disponible_hoy_real.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/visita_acciones_reales.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart' show PgTab;
import 'package:app/features/maqueta/pantallas_tecnico.dart'
    show TrabajoMaqueta;
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart' show miPerfilProvider;
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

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
      flush: true,
      onRefresh: _actualizar,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 22,
        children: [
          _Encabezado(conDisponibilidad: !estado.hasError),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: stack([
              if (estado.error case final error?)
                stack([
                  NoteK('red', 'help', _mensajeDeResumen(t, error)),
                  BtnK(
                    t.opinionesReintentar,
                    () => ref.invalidate(resumenTrabajoProvider),
                    kind: Bk.sec,
                  ),
                ], gap: 8),
              if (resumen case final datos?) ...[
                if (datos.verificacion != 'verificada') _FilaDeVerificacion(t),
                _Seccion(
                  t.trabajoProximasVisitas,
                  datos.visitas.length,
                  stack([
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
                  ], gap: 12),
                ),
              ],
              const SolicitudesNuevasReal(),
              if (resumen case final datos?) ...[
                _Seccion(
                  t.cotizarEnviadas,
                  datos.cotizaciones.length,
                  stack([
                    if (datos.cotizaciones.isEmpty)
                      sMut(t.trabajoEnviadasVacio),
                    for (final c in datos.cotizaciones) _TarjetaCotizacion(c),
                  ], gap: 12),
                ),
                _Terminadas(datos.terminadas),
                _Contadores(datos),
                _TarjetaDeNivel(datos),
              ],
            ], gap: 22),
          ),
        ],
      ),
    );
  }
}

final _disponibilidadDelResumen = Provider.autoDispose<AsyncValue<bool>>(
  (ref) => ref.watch(resumenTrabajoProvider).whenData((r) => r.disponibleHoy),
);

/// El encabezado azul de la maqueta: «Hola, nombre», oficios y modalidad de
/// `GET /tecnicos/me`, y el interruptor «Disponible hoy» dentro. Si el perfil
/// no llega, solo saluda: no se inventa nombre ni oficio.
class _Encabezado extends ConsumerWidget {
  const _Encabezado({required this.conDisponibilidad});

  /// Sin resumen (error) no hay valor confirmado que mostrar.
  final bool conDisponibilidad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final perfil = ref.watch(miPerfilProvider).asData?.value;
    final nombre = perfil?.nombre.trim().split(' ').first ?? '';
    final oficios = [
      for (final clave in perfil?.oficios ?? const <String>[])
        cats[clave]?.short ?? clave,
    ];
    final atencion = perfil?.atencion;
    final resumen = perfil == null
        ? null
        : [
            if (oficios.isEmpty) t.trabajoSinOficio else ...oficios,
            if (const {'domicilio', 'taller', 'ambos'}.contains(atencion))
              t.trabajoAtencion(atencion!),
          ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: k.dark ? const Color(0xFF1B3340) : k.navyBg,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: stack([
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              T(
                nombre.isEmpty ? t.trabajoHolaSinNombre : t.trabajoHola(nombre),
                size: 22,
                w: FontWeight.w800,
                color: Colors.white,
              ),
              if (resumen != null)
                T(
                  resumen,
                  size: 14,
                  w: FontWeight.w700,
                  color: const Color(0xFFD5E3E8),
                ),
            ],
          ),
        ),
        if (conDisponibilidad)
          DisponibleHoyReal(disponibilidad: _disponibilidadDelResumen),
      ], gap: 14),
    );
  }
}

/// «Verifica tu perfil» con borde, como en la maqueta.
class _FilaDeVerificacion extends StatelessWidget {
  const _FilaDeVerificacion(this.t);

  final AppLocalizations t;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: kc(context).line, width: 1.5),
    ),
    child: GroupK([
      LiK(
        'shield',
        t.trabajoVerificacion,
        sub: t.trabajoVerificacionPendiente,
        onTap: () => context.push(RT.verif),
        iconBg: kc(context).amberSoft,
        iconFg: kc(context).amberInk,
      ),
    ]),
  );
}

/// Un título de sección con su total, como «Próximas visitas (1)».
class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo, this.total, this.hijo);

  final String titulo;
  final int total;
  final Widget hijo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      h2(
        total > 0
            ? AppLocalizations.of(context).trabajoSeccionConTotal(titulo, total)
            : titulo,
      ),
      hijo,
    ],
  );
}

/// El servidor manda solo las 20 cotizaciones más recientes
/// (`TrabajoStore.ReadQuotesAsync`); con 20 la cuenta es «20+».
const _cotizacionesDelResumen = 20;

/// Los tres contadores de la maqueta con lo que manda el servidor.
class _Contadores extends StatelessWidget {
  const _Contadores(this.datos);

  final ResumenDeTrabajo datos;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final enviadas = datos.cotizaciones.length;
    final aceptadas = datos.cotizaciones
        .where((c) => c.estado == 'aceptada')
        .length;
    final incompleta = enviadas >= _cotizacionesDelResumen;
    String cuenta(int n) => incompleta ? t.trabajoContadorMas(n) : '$n';
    return Row(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (valor, etiqueta) in [
          (cuenta(enviadas), t.trabajoContadorEnviadas),
          (cuenta(aceptadas), t.trabajoContadorAceptadas),
          ('${datos.trabajosTerminados}', t.trabajoContadorTerminados),
        ])
          Expanded(
            child: MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  color: k.bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    T(valor, size: 17, w: FontWeight.w900),
                    T(etiqueta, size: 12.5, w: FontWeight.w700, color: k.mut),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// «Nivel: X» con la medalla, que abre «Mi reputación». El servidor no dice
/// cuántos trabajos faltan para el siguiente nivel, así que no se muestra.
class _TarjetaDeNivel extends StatelessWidget {
  const _TarjetaDeNivel(this.datos);

  final ResumenDeTrabajo datos;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    return GroupK([
      LiK(
        'award',
        switch (datos.nivel) {
          final String nivel => t.reputacionNivel(nivel),
          null => t.trabajoReputacion,
        },
        sub: switch (datos.calificacion) {
          final double nota => t.trabajoCalificacion(nota),
          null => t.trabajoNivelDetalle,
        },
        onTap: () => context.push(RT.reputacion),
        iconBg: k.amberSoft,
        iconFg: k.amberInk,
      ),
    ]);
  }
}

class _TarjetaVisita extends ConsumerWidget {
  const _TarjetaVisita(this.visita);

  final VisitaProxima visita;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final direccion = visita.direccion;
    final dia = DateFormat(
      'EEEE d',
      Localizations.localeOf(context).toString(),
    ).format(visita.dia);
    final comoLlegar = direccion != null && visita.modalidad == 'domicilio'
        ? BtnK(t.visitaComoLlegar, () async {
            final abierto = await ref
                .read(abridorDeEnlacesProvider)
                .abrir(Enlaces.mapa(direccion));
            if (!abierto && context.mounted) maq.toast(t.visitaSinMapas);
          }, kind: Bk.sec)
        : null;
    final confirmada = visita.estado == 'confirmada';
    final llegue = confirmada && visita.puedeLlegar
        ? BtnK(t.trabajoYaLlegue, () => context.push(RT.iniciar(visita.id)))
        : null;
    return CardK(
      child: stack([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SizedBox(
              width: 76,
              child: Column(
                children: [
                  h2(visita.hora, a: TextAlign.center),
                  sMut(
                    '${dia[0].toUpperCase()}${dia.substring(1)}',
                    a: TextAlign.center,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  T(
                    t.agendaModalidad(visita.modalidad),
                    size: 16.5,
                    w: FontWeight.w800,
                  ),
                  sMut(t.agendaEstado(visita.estado)),
                  sMut(visita.colonia),
                  if (direccion != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Icon(icn('pin'), size: 15, color: k.mut),
                        Expanded(child: sMut(direccion)),
                      ],
                    ),
                  T(
                    visita.precio == null
                        ? t.cotizarTope(visita.tope)
                        : t.cotizarMonto(visita.precio!),
                    w: FontWeight.w800,
                    color: k.navy,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (comoLlegar != null || llegue != null)
          Row(
            spacing: 10,
            children: [
              if (comoLlegar != null) Expanded(child: comoLlegar),
              if (llegue != null) Expanded(child: llegue),
            ],
          ),
        if (confirmada) ...[
          // Por qué todavía no sale el botón para validar el código.
          if (!visita.puedeLlegar) sMut(_porQueNoLlega(t, visita)),
          BtnK(
            t.visitaAusenteBoton,
            () => hojaClienteAusente(context, visita.id),
            kind: Bk.ghost,
            sm: true,
          ),
          // El técnico también puede proponer otra fecha o cancelar
          // (VIS-04 y VIS-06; spec 040, D-04: viven en Trabajo).
          BtnK(
            t.visitaReprogramar,
            () => hojaReprogramarVisita(context, visita.id, tecnico: true),
            kind: Bk.sec,
          ),
          BtnK(
            t.visitaCancelar,
            () => hojaCancelarVisita(context, visita.id, tecnico: true),
            kind: Bk.ghost,
          ),
        ],
        if (visita.estado == 'en_curso')
          BtnK(t.visitaTerminarBoton, () => context.push(RT.cerrar(visita.id))),
      ], gap: 12),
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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Pill(
              t.cotizarEstado(c.estado),
              kind: switch (c.estado) {
                'aceptada' => 'green',
                'enviada' => 'navy',
                _ => 'gray',
              },
            ),
            sMut(
              MaterialLocalizations.of(context)
                  .formatMediumDate(c.enviadaEn.toLocal()),
            ),
          ],
        ),
        h3(c.oficio),
        T('${t.cotizarTipo(c.tipoPrecio)} · $precio'),
        if (motivo != null) sMut(motivo),
      ], gap: 8),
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
