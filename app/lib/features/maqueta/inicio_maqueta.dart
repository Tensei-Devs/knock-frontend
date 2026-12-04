import 'dart:async';

import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/cliente_api_provider.dart' show urlApiProvider;
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion_provider.dart'
    show sesionIniciadaProvider;
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/inicio/presentation/zona/hoja_de_zona.dart';
import 'package:app/features/inicio/inicio.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/avisos_reales.dart';
import 'package:app/features/maqueta/agenda_real.dart';
import 'package:app/features/maqueta/campo_buscar.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/globo_real.dart';
import 'package:app/features/maqueta/oficios_reales.dart';
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart';
import 'package:app/features/maqueta/pantallas_tecnico.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/maqueta/cobertura.dart';
import 'package:app/features/maqueta/mapa_google.dart';
import 'package:app/features/maqueta/mapa_tecnicos_real.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/features/visita/visita.dart' show agendaControllerProvider;
import 'package:app/features/maqueta/lista_tecnicos_reales.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:app/features/previa/presentation/panel_expertos.dart'
    show TamanosPanel;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'
    show LatLng, LatLngBounds;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Inicio con mapa y panel de expertos (`S.inicioMapa` de la maqueta). Sirve
/// con sesión y sin ella (sin sesión: «Entrar» en lugar de los avisos).
/// Alto de los botones acercar, alejar y «Mi ubicación» (3 de 48 y 2
/// espacios de 8).
const _altoControles = 3 * 48.0 + 2 * 8;

/// Alto del globo de mensajes (58) y su separación de los controles (12).
const _altoGlobo = 58.0 + 12;

class InicioMaqueta extends ConsumerStatefulWidget {
  const InicioMaqueta({super.key, required this.conCuenta});
  final bool conCuenta;
  @override
  ConsumerState<InicioMaqueta> createState() => _InicioMaquetaState();
}

class _InicioMaquetaState extends ConsumerState<InicioMaqueta> {
  final _mapa = ControlMapaGoogle();
  String? _sel;
  LatLng _centroMapa = centroPorDefecto;
  final _ext = ValueNotifier<double>(TamanosPanel.mitad);
  final _panel = DraggableScrollableController();
  String? _cat;
  bool _full = false;
  bool _work = false;
  String? _selV;
  double _panelSize = TamanosPanel.mitad;
  static const double _maxPanel = .8;
  static const _cpos = {
    'ml': (500.0, 720.0),
    'ap': (420.0, 640.0),
    'jr': (640.0, 680.0),
    'lc': (690.0, 770.0),
    'rg': (560.0, 620.0),
    'cv': (520.0, 750.0),
    'yo': (600.0, 700.0),
  };

  List<MarcadorAgenda> _agenda() {
    if (!_work) return const [];
    if (ref.read(solicitudesRealesActivasProvider)) {
      // Con servidor: los pines salen de `zona` de la agenda (spec 040).
      final pagina = ref.read(agendaControllerProvider).value;
      if (pagina == null) return const [];
      return marcadoresDeAgendaReal(
        pagina.items,
        seleccionada: _selV,
        alTocar: (visita) {
          setState(() => _selV = visita.id);
          _snap(TamanosPanel.mitad);
        },
      );
    }
    final out = <MarcadorAgenda>[];
    for (final v in maq.pv.visits.where((x) => !x.done)) {
      final p = _cpos[v.cid] ?? (580.0, 700.0);
      out.add(
        MarcadorAgenda(
          id: v.id,
          x: p.$1,
          y: p.$2,
          texto: v.time,
          icono: null,
          seleccionado: _selV == v.id,
          alTocar: () {
            setState(() => _selV = v.id);
            _snap(TamanosPanel.mitad);
          },
        ),
      );
    }
    for (final r in maq.pv.myReqs.where((x) => x.k == 'nuevas')) {
      final p = _cpos[r.cid] ?? (580.0, 700.0);
      out.add(
        MarcadorAgenda(
          id: r.id,
          x: p.$1 + 18,
          y: p.$2 + 22,
          texto: tr('Nueva'),
          icono: icn(iconoDeOficio(r.cat)),
          alTocar: () {
            maq.pv.ensureThread(r);
            unawaited(context.push(RT.chat(r.cid, r.id)));
          },
        ),
      );
    }
    return out;
  }

  /// La cámara encuadra todos los pines de «Mi agenda» (spec 040, CA-E01).
  Future<void> _encuadrarAgenda() => _mapa.ajustar([
    for (final a in _agenda())
      a.posicion ?? posicionDeMundo(_centroMapa, a.x, a.y),
  ]);

  bool _fuera = false;
  String? _ultimaEvaluada;

  /// Ubicación de la persona (real o simulada): si cae fuera de las zonas
  /// de Knock se muestra «¡Pronto estaremos cerca de ti!»; si cae dentro, la
  /// colonia se toma de la zona más cercana.
  LatLng? _pendienteUbic;

  /// Mapa real: lo que muestra la cámara, los últimos grupos recibidos (para
  /// que los pines no parpadeen al mover) y la ubicación de la persona.
  (LatLngBounds, double)? _vista;
  List<GrupoMapa> _grupos = const [];
  PaginaTecnicos? _pagina;
  String? _oficioDeGrupos;
  ({double lat, double lng})? _ubicacion;

  void _alMoverCamara(LatLngBounds limites, double zoom) {
    if (!mounted) return;
    setState(() => _vista = (limites, zoom));
  }

  void _alTocarGrupo(GrupoMapa grupo) {
    final id = grupo.tecnicoId;
    if (id != null) {
      unawaited(abrirTecnicoDelMapa(context, ref, id));
      return;
    }
    // Quienes comparten el centro de una colonia no se separan al acercar: de
    // cerca se abre la lista.
    if ((_vista?.$2 ?? zoomDeColonia) >= 15) {
      _snap(_maxPanel);
      return;
    }
    unawaited(_mapa.ir(LatLng(grupo.latitud, grupo.longitud), zoom: 15));
  }

  /// Pide los puntos de todo el país y encuadra el mapa en ellos.
  Future<void> _verExpertos() async {
    try {
      final grupos = await ref
          .read(buscarTecnicosRepositoryProvider)
          .mapa(
            norte: '33',
            sur: '14',
            este: '-86',
            oeste: '-118',
            zoom: '$zoomDeAgrupacion',
            oficio: _cat,
          );
      if (!mounted) return;
      _snap(TamanosPanel.asomado);
      await _mapa.ajustar([
        for (final g in grupos) LatLng(g.latitud, g.longitud),
      ]);
    } on Failure catch (falla) {
      if (mounted) {
        maq.toast(mensajeDeError(AppLocalizations.of(context), falla));
      }
    }
  }

  void _alCargarLista(PaginaTecnicos pagina) {
    if (identical(_pagina, pagina)) return;
    setState(() => _pagina = pagina);
  }

  /// «N expertos cerca de ti» solo si la lista está completa.
  String _tituloReal(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = _pagina;
    return p == null || p.items.isEmpty || p.siguiente != null
        ? t.tecnicosListadoTitulo
        : t.tecnicosCercaDeTi(p.items.length);
  }

  Future<void> _alUbicar(LatLng p) async {
    // Con otra pestaña a la vista se espera a que Inicio vuelva a mostrarse.
    if (!TickerMode.valuesOf(context).enabled) {
      _pendienteUbic = p;
      return;
    }
    final clave =
        '${p.latitude.toStringAsFixed(4)},${p.longitude.toStringAsFixed(4)}';
    if (_ultimaEvaluada == clave) return;
    _ultimaEvaluada = clave;
    setState(() => _ubicacion = (lat: p.latitude, lng: p.longitude));
    // La cobertura la decide el servidor (`GET /colonias/en-punto`, spec 017,
    // R-05); las coordenadas solo salen en esta petición y se descartan (R-03).
    final ResultadoColonia r;
    try {
      r = await ref
          .read(coloniasRepositoryProvider)
          .enPunto(latitud: p.latitude, longitud: p.longitude);
    } on Failure {
      // Sin respuesta no se asume nada: se conserva la zona y se podrá reintentar.
      _ultimaEvaluada = null;
      return;
    }
    if (!mounted) return;
    final c = r.colonia;
    if (r.enCobertura && c != null) {
      maq.user.col = c.nombre;
      maq.user.cp = c.cp;
      setState(() => _fuera = false);
      maq.refresh();
      return;
    }
    setState(() => _fuera = true);
    if (await mostrarFueraDeCobertura(context) && mounted) {
      await _elegirZona();
    }
  }

  @override
  void initState() {
    super.initState();
    // Al volver a entrar con la eliminación programada se ofrece cancelarla.
    if (widget.conCuenta && maq.delAt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          hoja<void>(
            context,
            (ctx, _) => stack([
              sheetH(ctx, 'Tu cuenta se está eliminando', big: true),
              rich(
                'Se eliminará el **${longDate(maq.delAt!)}**. Si entras ahora puedes cancelar la eliminación.',
                w: FontWeight.w400,
              ),
              BtnK('Cancelar la eliminación', () {
                maq.cancelDelete();
                Navigator.pop(ctx);
                maq.toast('Cancelaste la eliminación de tu cuenta');
              }),
              BtnK(
                'Seguir con la eliminación',
                () => Navigator.pop(ctx),
                kind: Bk.ghost,
              ),
            ]),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _mapa.dispose();
    _ext.dispose();
    _panel.dispose();
    super.dispose();
  }

  void _snap(double v) => _panel.animateTo(
    v,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  /// La zona guardada en el perfil que ya se llevó a la tarjeta.
  (String, String?)? _zonaDelPerfil;

  /// La tarjeta muestra la colonia y el código postal guardados (spec 017,
  /// CA-07). Se toma una vez por cada zona distinta del perfil, para no pisar
  /// lo que la persona elija después en esta pantalla.
  void _tomarZonaDelPerfil() {
    if (!widget.conCuenta || !ref.watch(sesionIniciadaProvider)) return;
    final perfil = perfilCargado(ref.watch(perfilControllerProvider));
    ref.watch(zonaRevisionProvider);
    // Sin zona en el perfil (o sin conexión) vale la guardada en el teléfono
    // (`knock.zona`, R-10).
    final local = ref.watch(zonaLocalRepositoryProvider).leer();
    final colonia = perfil?.colonia;
    final (String, String?) zona;
    if (colonia != null && colonia.isNotEmpty) {
      zona = (colonia, perfil?.codigoPostal);
    } else if (local != null) {
      zona = (local.nombre, local.cp);
    } else {
      return;
    }
    if (zona == _zonaDelPerfil) return;
    _zonaDelPerfil = zona;
    maq.user.col = zona.$1;
    maq.user.cp = zona.$2 ?? '';
  }

  /// La colonia se elige por código postal o ubicación con el selector de la
  /// app y se guarda (spec 017, D-09). Sin cuenta, primero hay que entrar.
  Future<void> _elegirZona() async {
    if (!widget.conCuenta) {
      context.go('/entrar');
      return;
    }
    await elegirZonaEnHoja(context);
    // Se vuelve a tomar la zona guardada, aunque sea la misma de antes.
    if (mounted) {
      setState(() {
        _zonaDelPerfil = null;
        _fuera = false;
      });
    }
  }

  String _zonaVisible() {
    if (maq.user.col.isEmpty) return tr('Elige tu zona');
    return maq.user.cp.isEmpty
        ? maq.user.col
        : '${maq.user.col} · ${maq.user.cp}';
  }

  @override
  Widget build(BuildContext context) {
    final esTecnico = ref.watch(esTecnicoProvider);
    final datosReales = ref.watch(solicitudesRealesActivasProvider);
    // El mapa y la lista de técnicos son públicos: se piden también sin
    // sesión. Lo propio (agenda, avisos) sigue pidiendo [datosReales].
    final hayServidor =
        datosReales || normalizarUrlApi(ref.watch(urlApiProvider)) != null;
    _tomarZonaDelPerfil();
    if (_pendienteUbic != null && TickerMode.valuesOf(context).enabled) {
      final p = _pendienteUbic!;
      _pendienteUbic = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_alUbicar(p));
      });
    }
    if (_work && datosReales) {
      ref
        ..watch(agendaControllerProvider)
        ..listen(agendaControllerProvider, (anterior, siguiente) {
          // La primera vez que llegan los pines la cámara los encuadra.
          if (anterior?.value == null && siguiente.value != null) {
            unawaited(_encuadrarAgenda());
          }
        });
    }
    final vista = _vista;
    final consulta = hayServidor && vista != null
        ? consultaDeVista(vista.$1, _cat)
        : null;
    if (_oficioDeGrupos != _cat || !hayServidor) {
      _oficioDeGrupos = _cat;
      _grupos = const [];
      _pagina = null;
    }
    if (consulta != null) {
      final mapa = ref.watch(mapaTecnicosControllerProvider(consulta));
      if (mapa.hasError) {
        _grupos = const [];
      } else if (mapa.value case final vista?) {
        _grupos = vista.datos;
      }
    }
    return MaqBuilder((context) {
      final k = kc(context);
      final c = _cat != null ? cats[_cat]! : null;
      // Sin cuenta no hay expertos que mostrar: nunca se inventan.
      final list = <Prov>[
        if (widget.conCuenta && maq.conEjemplos)
          ...provs.values.where(
            (o) => !o.esReal && (c == null || o.cat == c.id),
          ),
      ]..sort((a, b) => a.km.compareTo(b.km));
      if (_sel != null && list.any((o) => o.id == _sel)) {
        final s0 = list.firstWhere((o) => o.id == _sel);
        list
          ..remove(s0)
          ..insert(0, s0);
      }
      final pend = widget.conCuenta
          ? maq.jobs
                .where((j) => j.status == 'cotizando' && j.quotes.isNotEmpty)
                .firstOrNull
          : null;
      final bar = BarraMarcaK(
        title: 'Inicio',
        right: widget.conCuenta
            ? Stack(
                children: [
                  IconButton(
                    onPressed: () => context.push(RM.avisos),
                    icon: Icon(icn('bell'), color: k.ink),
                    tooltip: tr('Avisos'),
                  ),
                  Positioned(
                    top: 9,
                    right: 10,
                    child: ContadorDeAvisos(
                      marca: (sinLeer) => Semantics(
                        label: '${sinLeer.texto} ${tr('sin leer')}',
                        child: const _PuntoDeAvisos(),
                      ),
                      ejemplo: maq.cUnread || maq.pv.notifUnread > 0
                          ? const _PuntoDeAvisos()
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              )
            : BtnK(
                'Entrar',
                () => context.go('/entrar'),
                kind: Bk.sec,
                sm: true,
                auto: true,
                icon: 'user',
              ),
      );
      final top = Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            CampoBuscarK(fondo: k.surface, elevacion: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                spacing: 8,
                children: [
                  if (esTecnico)
                    ChipK(
                      'Mi agenda',
                      icon: 'cal',
                      work: true,
                      on: _work,
                      onTap: () {
                        setState(() {
                          _work = !_work;
                          _selV = null;
                        });
                        if (_work) unawaited(_encuadrarAgenda());
                      },
                    ),
                  ChipK(
                    'Todos',
                    on: _cat == null,
                    onTap: () => setState(() => _cat = null),
                  ),
                  if (maq.oficiosError && maq.oficios.isEmpty)
                    const AvisoOficios(),
                  for (final id in maq.oficios)
                    ChipK(
                      cats[id]!.plain,
                      icon: iconoDeOficio(id),
                      on: _cat == id,
                      onTap: () => setState(() => _cat = id),
                    ),
                  ChipK(
                    'No sé cuál',
                    icon: 'sparkle',
                    onTap: () => context.push(RM.asistente),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      return Scaffold(
        backgroundColor: k.bg,
        body: SafeArea(
          child: Column(
            children: [
              bar,
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, caja) =>
                            ValueListenableBuilder<double>(
                              valueListenable: _ext,
                              builder: (context, e, _) => MapaGoogleKnock(
                                control: _mapa,
                                expertos: hayServidor ? const [] : list,
                                grupos: _grupos,
                                alTocarGrupo: _alTocarGrupo,
                                fichas: {
                                  for (final f
                                      in _pagina?.items ??
                                          const <TecnicoEncontrado>[])
                                    f.id: f,
                                },
                                alMoverCamara: _alMoverCamara,
                                seleccionado: _sel,
                                agenda: _agenda(),
                                padInferior:
                                    caja.maxHeight *
                                    e.clamp(
                                      TamanosPanel.asomado,
                                      TamanosPanel.mitad,
                                    ),
                                centroAlCrear: (c) => _centroMapa = c,
                                alUbicar: _alUbicar,
                                alTocarFondo: () {
                                  if (_panelSize > TamanosPanel.asomado + .02) {
                                    _snap(TamanosPanel.asomado);
                                  }
                                },
                                alTocarExperto: (o) {
                                  setState(() => _sel = o.id);
                                  unawaited(context.push(RM.experto(o.id)));
                                },
                              ),
                            ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 0,
                      bottom: 0,
                      child: ValueListenableBuilder<double>(
                        valueListenable: _ext,
                        builder: (context, e, _) => LayoutBuilder(
                          builder: (context, caja) {
                            final abajo =
                                caja.maxHeight *
                                    e.clamp(0, TamanosPanel.mitad) +
                                12;
                            // El globo de mensajes va con los controles del
                            // mapa y sube con el panel: abajo a la derecha
                            // tapaba «Ver lista» y «Ver dónde están los
                            // expertos» (KNOCK-288). Encima de los controles
                            // si cabe; si no, a su lado.
                            final encima =
                                caja.maxHeight - abajo >=
                                _altoControles + _altoGlobo;
                            final controles = [
                              // Sin cuenta (previa) no hay mensajes.
                              if (widget.conCuenta)
                                const GloboReal(tecnico: false),
                              ControlesMapaGoogle(control: _mapa),
                            ];
                            return Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: abajo),
                                child: encima
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        spacing: 12,
                                        children: controles,
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        spacing: 12,
                                        children: controles,
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: NotificationListener<DraggableScrollableNotification>(
                        onNotification: (n) {
                          _ext.value = n.extent;
                          _panelSize = n.extent;
                          final f = n.extent > .65;
                          if (f != _full) setState(() => _full = f);
                          return false;
                        },
                        child: DraggableScrollableSheet(
                          controller: _panel,
                          initialChildSize: TamanosPanel.mitad,
                          minChildSize: TamanosPanel.asomado,
                          maxChildSize: _maxPanel,
                          snap: true,
                          snapSizes: const [
                            TamanosPanel.asomado,
                            TamanosPanel.mitad,
                            _maxPanel,
                          ],
                          builder: (context, scroll) => Material(
                            color: k.surface,
                            elevation: 12,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(26),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: SingleChildScrollView(
                              controller: scroll,
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 12,
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Container(
                                        width: 48,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: k.line,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    spacing: 12,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            h3(
                                              hayServidor
                                                  ? _tituloReal(context)
                                                  : list.isEmpty
                                                  ? tr(
                                                      'Aún no hay técnicos en tu zona',
                                                    )
                                                  : '${list.length} ${c?.people ?? 'expertos'} cerca de ti',
                                            ),
                                            InkWell(
                                              onTap: () =>
                                                  unawaited(_elegirZona()),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 2,
                                                    ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  spacing: 4,
                                                  children: [
                                                    Icon(
                                                      icn('pin'),
                                                      size: 16,
                                                      color: k.navy,
                                                    ),
                                                    Flexible(
                                                      child: T(
                                                        _fuera
                                                            ? tr(
                                                                'Escribe tu código postal ▾',
                                                              )
                                                            : '${_zonaVisible()} ▾',
                                                        size: 14,
                                                        w: FontWeight.w800,
                                                        color: k.navy,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _snap(
                                          _panelSize < .3
                                              ? TamanosPanel.mitad
                                              : TamanosPanel.asomado,
                                        ),
                                        icon: Icon(
                                          _panelSize < .3
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: k.mut,
                                        ),
                                        tooltip: tr(
                                          'Mostrar más o menos la lista',
                                        ),
                                      ),
                                      ChipK(
                                        _full ? 'Ver mapa' : 'Ver lista',
                                        icon: _full ? 'map' : 'list',
                                        onTap: () => _snap(
                                          _full
                                              ? TamanosPanel.mitad
                                              : _maxPanel,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (esTecnico && _work)
                                    ref.watch(solicitudesRealesActivasProvider)
                                        ? const AgendaReal()
                                        : AgendaEnMapaBloque(selV: _selV),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => context.go('/explorar'),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: k.navySoft,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        spacing: 14,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: k.surface,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              icn('sparkle'),
                                              color: k.navy,
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                T(
                                                  'Explorar servicios y trabajos',
                                                  w: FontWeight.w900,
                                                  color: k.navy,
                                                ),
                                                sMut(
                                                  'Ideas, precios y fotos de trabajos reales',
                                                  size: 13.5,
                                                  color: k.navy,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            color: k.navy,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (pend != null)
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () =>
                                          context.push(RM.comparar(pend.id)),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: k.navyBg,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          spacing: 12,
                                          children: [
                                            const Icon(
                                              Icons.notifications_none,
                                              color: Colors.white,
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  T(
                                                    '${pend.quotes.length} cotizaciones listas',
                                                    w: FontWeight.w900,
                                                    color: Colors.white,
                                                  ),
                                                  T(
                                                    '«${pend.title}»',
                                                    size: 13,
                                                    w: FontWeight.w700,
                                                    color: const Color(
                                                      0xFFD5E3E8,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Pill('Ver', kind: 'amber'),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (c != null)
                                    BtnK(
                                      'Pedir cotización a ${c.people} cerca',
                                      () {
                                        maq.startReq(cat: c.id);
                                        if (pedirCuenta(
                                          context,
                                          RM.solicitar,
                                        )) {
                                          unawaited(context.push(RM.solicitar));
                                        }
                                      },
                                      sm: true,
                                      icon: 'send',
                                    ),
                                  if (hayServidor) ...[
                                    EstadoDelMapaReal(
                                      consulta: consulta,
                                      alVerExpertos:
                                          _pagina?.items.isEmpty ?? true
                                          ? null
                                          : () => unawaited(_verExpertos()),
                                    ),
                                    ListaTecnicosReales(
                                      oficio: c?.id,
                                      ubicacion: _ubicacion,
                                      alCargar: _alCargarLista,
                                    ),
                                  ] else
                                    for (final o in list)
                                      InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () =>
                                            context.push(RM.experto(o.id)),
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: k.surface,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            border: Border.all(color: k.line2),
                                          ),
                                          child: Row(
                                            spacing: 12,
                                            children: [
                                              Av.prov(o, size: 46),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    T(
                                                      o.name,
                                                      w: FontWeight.w900,
                                                    ),
                                                    sMut(
                                                      '${cats[o.cat]!.short} · ${whereTxt(o)}',
                                                      size: 13.5,
                                                    ),
                                                    Wrap(
                                                      spacing: 6,
                                                      crossAxisAlignment:
                                                          WrapCrossAlignment
                                                              .center,
                                                      children: [
                                                        rateW(o, size: 13.5),
                                                        sMut(
                                                          '(${o.n})',
                                                          size: 13.5,
                                                        ),
                                                        sMut(
                                                          '· ${o.km} km',
                                                          size: 13.5,
                                                        ),
                                                        if (o.today)
                                                          T(
                                                            '· Hoy',
                                                            size: 13.5,
                                                            w: FontWeight.w700,
                                                            color: k.greenInk,
                                                          ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Icon(
                                                Icons.chevron_right,
                                                color: k.mut,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  if (widget.conCuenta && maq.remind)
                                    GroupK([
                                      LiK(
                                        'car',
                                        'Tu auto: ya toca cambio de aceite',
                                        sub: 'Pasaron 6 meses del último',
                                        onTap: () => context.push(RM.miCasa),
                                        iconBg: k.amberSoft,
                                        iconFg: k.amberInk,
                                      ),
                                    ]),
                                  InkWell(
                                    onTap: () => context.push(RM.ayuda()),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 4,
                                      ),
                                      child: Row(
                                        spacing: 14,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: k.greenSoft,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              icn('shield'),
                                              color: k.green,
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const T(
                                                  'Mira cómo verificamos a los expertos',
                                                  w: FontWeight.w800,
                                                ),
                                                sMut(
                                                  'La insignia verde significa identidad verificada',
                                                  size: 13.5,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            color: k.mut,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(left: 0, right: 0, top: 0, child: top),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PuntoDeAvisos extends StatelessWidget {
  const _PuntoDeAvisos();

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: kc(context).amber,
      shape: BoxShape.circle,
      border: Border.all(color: kc(context).surface, width: 2),
    ),
  );
}
