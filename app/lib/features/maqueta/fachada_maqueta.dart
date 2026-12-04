import 'dart:async';

import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/router/app_shell.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/widgets/pantalla_sensible.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/maqueta/anim_k.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/cotizar_real.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/enviar_verificacion_real.dart';
import 'package:app/features/maqueta/entrada_maqueta.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/explorar_maqueta.dart';
import 'package:app/features/maqueta/globo_real.dart';
import 'package:app/features/maqueta/inicio_maqueta.dart';
import 'package:app/features/maqueta/llegada_real.dart';
import 'package:app/features/maqueta/mi_perfil_real.dart';
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/pantalla_segun_sesion.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart';
import 'package:app/features/maqueta/pantallas_buscar.dart';
import 'package:app/features/maqueta/pantallas_cuenta.dart';
import 'package:app/features/maqueta/pantallas_solicitud.dart';
import 'package:app/features/maqueta/pantallas_tecnico.dart';
import 'package:app/features/maqueta/pantallas_tecnico2.dart';
import 'package:app/features/maqueta/solicitudes_reales.dart';
import 'package:app/features/maqueta/terminar_servicio_real.dart';
import 'package:app/features/maqueta/trabajo_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/maqueta/verificacion_real.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/oficios/oficios.dart';
import 'package:app/features/oficios/presentation/oficios_controller.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/features/verificacion/verificacion.dart'
    show NivelDeVerificacion;
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Fachada del modo maqueta (spec 045). Es lo único de `features/maqueta/` que
// el resto de la app puede importar: el router, el cascarón de la barra y la
// raíz `KnockApp` piden aquí las pantallas y los ganchos, y solo cuando la
// bandera `MODO_MAQUETA` está activa. El estado, los datos y la lógica
// simulada no salen de esta carpeta.

/// Pantallas de la maqueta que sustituyen a las reales en modo maqueta.
abstract final class PantallasMaqueta {
  /// Ruta del registro de técnico de la maqueta.
  static const registroTecnico = RT.registro;

  static Widget previa() => const InicioMaqueta(conCuenta: false);
  static Widget entrada({String paso = 'phone'}) => EntradaMaqueta(paso: paso);
  static Widget inicio() => const InicioMaqueta(conCuenta: true);
  static Widget explorar() => const ExplorarMaqueta();
  static Widget actividad() => const ActividadMaqueta();
  static Widget trabajo() => const TrabajoSegunSesion();
  static Widget cuenta() => const CuentaMaqueta();

  /// Al cerrar la sesión: fuera el nombre, la colonia y el registro de técnico
  /// de esa cuenta. El celular lo borra quien cierra (`olvidarTelefono`).
  static void olvidarCuenta() {
    final inicial = UserData();
    maq.user
      ..name = inicial.name
      ..first = inicial.first
      ..col = inicial.col
      ..cp = inicial.cp
      ..addr = inicial.addr
      ..photoPath = inicial.photoPath;
    maq.pv.me
      ..registered = false
      ..name = '';
  }

  /// La conversación real (spec 047), con la maqueta encendida o apagada.
  static Widget conversacion(String id, {String? tecnicoId}) =>
      ConversacionReal(conversacionId: id, tecnicoId: tecnicoId);
  static Widget configuracion() => const ConfigMaqueta();
}

/// Rutas `/m/...` de la maqueta (solo se registran en modo maqueta).
GoRoute rutaMaqueta() => GoRoute(
  path: '/m',
  redirect: (context, state) => state.uri.path == '/m' ? Rutas.inicio : null,
  routes: [
    GoRoute(
      path: 'buscar',
      builder: (c, s) => BuscarScreen(focus: s.extra == 'focus'),
    ),
    GoRoute(
      path: 'experto/:id',
      builder: (c, s) => PerfilScreen(id: s.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'opiniones',
          builder: (c, s) => OpinionesScreen(id: s.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: 'asistente',
      builder: (c, s) {
        final e = s.extra;
        final dato = e is Map ? e['texto'] : e;
        final texto = dato is String ? dato : null;
        return Consumer(
          builder: (c, ref, _) => ref.watch(asistenteDisponibleProvider)
              ? AsistenteChatReal(texto: texto)
              // Con API el asistente simulado no existe (spec 045, REAL-06):
              // sin sesión se pide entrar y se regresa aquí.
              : ref.watch(apiConfiguradaProvider)
              ? const _DesvioDelAsistente()
              : AsistenteScreen(
                  texto: texto,
                  cat: e is Map ? e['cat'] as String? : null,
                ),
        );
      },
    ),
    ...rutasAsistente(),
    GoRoute(path: 'solicitar', builder: (c, s) => const SolicitarScreen()),
    GoRoute(
      path: 'enviada/:id',
      builder: (c, s) => EnviadaScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: 'comparar/:id',
      builder: (c, s) => CompararScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: 'visita/:id',
      // Código de 4 dígitos: ventana segura (spec 048, §7; spec 016, CA-E01).
      builder: (c, s) =>
          PantallaSensible(child: VisitaMaqueta(id: s.pathParameters['id']!)),
    ),
    GoRoute(
      path: 'cita/:id',
      builder: (c, s) => CitaScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: 'calificar/:id',
      builder: (c, s) => CalificarScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: 'reportar/:id',
      builder: (c, s) => ReportarScreen(
        id: s.pathParameters['id']!,
        pid: s.uri.queryParameters['pid'],
        noTermino: s.uri.queryParameters['nodone'] == '1',
      ),
    ),
    GoRoute(
      path: 'compartir/:id',
      builder: (c, s) => CompartirScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(
      path: 'bloquear/:id',
      builder: (c, s) => BloquearScreen(id: s.pathParameters['id']!),
    ),
    GoRoute(path: 'mensajes', builder: (c, s) => const MensajesScreen()),
    GoRoute(
      path: 'chat/:id',
      builder: (c, s) => _SoloSinServidor(
        destino: RM.mensajes,
        child: ChatScreen(id: s.pathParameters['id']!),
      ),
    ),
    GoRoute(path: 'mi-casa', builder: (c, s) => const MiCasaScreen()),
    GoRoute(path: 'confianza', builder: (c, s) => const ConfianzaScreen()),
    GoRoute(path: 'avisos', builder: (c, s) => const AvisosScreen()),
    GoRoute(
      path: 'avisos-config',
      builder: (c, s) => const AvisosConfigScreen(),
    ),
    GoRoute(path: 'aviso-privacidad', builder: (c, s) => const AvisoScreen()),
    GoRoute(
      path: 'terminos',
      // Con API los términos son la página de la landing; la pantalla con el
      // texto de la maqueta solo existe sin servidor (spec 028, TER-A2).
      builder: (c, s) => Consumer(
        builder: (c, ref, _) => ref.watch(apiConfiguradaProvider)
            ? const _TerminosEnLaLanding()
            : const TerminosScreen(),
      ),
    ),
    // Datos de la cuenta, exportación y eliminación: ventana segura (spec 048,
    // §7).
    GoRoute(
      path: 'privacidad',
      builder: (c, s) => PantallaSensible(
        child: PrivacidadScreen(sesiones: s.uri.queryParameters['s'] == '1'),
      ),
    ),
    GoRoute(
      path: 'eliminar/1',
      builder: (c, s) => const PantallaSensible(child: Eliminar1Screen()),
    ),
    GoRoute(
      path: 'eliminar/2',
      builder: (c, s) => const PantallaSensible(child: Eliminar2Screen()),
    ),
    GoRoute(path: 'eliminado', builder: (c, s) => const EliminadoScreen()),
    GoRoute(
      path: 'ayuda',
      builder: (c, s) => AyudaScreen(
        tema: int.tryParse(s.uri.queryParameters['t'] ?? '') ?? 1,
      ),
    ),
    // Solo para revisar la entrada en debug: pasos nombre, zona y foto.
    GoRoute(
      path: 'entrada-prueba',
      builder: (c, s) => const EntradaMaqueta(paso: 'name'),
    ),
    GoRoute(path: 'sin-conexion', builder: (c, s) => const SinConexionScreen()),
    GoRoute(
      path: 'tecnico',
      redirect: (context, state) =>
          state.uri.path == '/m/tecnico' ? Rutas.inicio : null,
      routes: [
        GoRoute(path: 'registro', builder: (c, s) => const TecRegistroScreen()),
        GoRoute(
          path: 'verificacion',
          builder: (c, s) => PantallaSegunSesion(
            titulo: 'Verificación',
            real: const EstadoDeVerificacionReal(),
            // El ejemplo es el flujo de captura: ventana segura (spec 048).
            ejemplo: (_) => const PantallaSensible(child: VerifScreen()),
          ),
        ),
        // Consentimiento, captura y revisión: ventana segura (spec 048, §7;
        // spec 018, CA-E01).
        GoRoute(
          path: 'verificacion/enviar',
          builder: (c, s) => PantallaSensible(
            child: PantallaSegunSesion(
              titulo: AppLocalizations.of(c).verificacionEmpezar,
              real: EnviarVerificacionReal(
                nivel:
                    NivelDeVerificacion.leer(s.uri.queryParameters['nivel']) ??
                    NivelDeVerificacion.basica,
              ),
              ejemplo: (_) => const VerifScreen(),
            ),
          ),
        ),
        GoRoute(path: 'pendiente', builder: (c, s) => const PendienteScreen()),
        GoRoute(
          path: 'verificado',
          builder: (c, s) => const VerificadoScreen(),
        ),
        GoRoute(path: 'rechazada', builder: (c, s) => const RechazadaScreen()),
        GoRoute(path: 'mensajes', builder: (c, s) => const TecMensajesScreen()),
        GoRoute(
          path: 'chat/:cid/:rid',
          builder: (c, s) => _SoloSinServidor(
            destino: RT.mensajes,
            child: TecChatScreen(
              cid: s.pathParameters['cid']!,
              rid: s.pathParameters['rid']!,
            ),
          ),
        ),
        GoRoute(
          path: 'cotizar/:rid',
          builder: (c, s) => PantallaSegunSesion(
            titulo: AppLocalizations.of(c).cotizarTitulo,
            real: CotizarReal(solicitudId: s.pathParameters['rid']!),
            ejemplo: (_) => CotizarScreen(rid: s.pathParameters['rid']!),
          ),
        ),
        // El técnico captura el código de la visita: ventana segura (spec
        // 048, §7; spec 016, CA-E01).
        GoRoute(
          path: 'iniciar/:vid',
          builder: (c, s) => PantallaSensible(
            child: PantallaSegunSesion(
              titulo: AppLocalizations.of(c).llegadaTitulo,
              real: LlegadaReal(visitaId: s.pathParameters['vid']!),
              ejemplo: (_) => IniciarScreen(vid: s.pathParameters['vid']!),
            ),
          ),
        ),
        GoRoute(
          path: 'cerrar/:vid',
          builder: (c, s) => PantallaSegunSesion(
            titulo: AppLocalizations.of(c).visitaTerminarBoton,
            real: TerminarServicioReal(visitaId: s.pathParameters['vid']!),
            ejemplo: (_) => CerrarScreen(vid: s.pathParameters['vid']!),
          ),
        ),
        GoRoute(
          path: 'perfil',
          builder: (c, s) => PantallaSegunSesion(
            titulo: 'Tu perfil público',
            real: const MiPerfilReal(),
            ejemplo: (_) => const PerfilEditarScreen(),
          ),
        ),
        GoRoute(
          path: 'reputacion',
          builder: (c, s) => const ReputacionScreen(),
        ),
      ],
    ),
  ],
);

/// Una pantalla simulada: con API (compilación de tienda) no se monta y se
/// lleva a [destino] (spec 045, REAL-01 y REAL-07).
class _SoloSinServidor extends ConsumerWidget {
  const _SoloSinServidor({required this.destino, required this.child});

  final String destino;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(apiConfiguradaProvider) ? _Desvio(destino) : child;
}

/// Lleva a [destino] en cuanto se pinta el primer cuadro.
class _Desvio extends StatefulWidget {
  const _Desvio(this.destino);

  final String destino;

  @override
  State<_Desvio> createState() => _DesvioState();
}

class _DesvioState extends State<_Desvio> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(widget.destino);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Con API, `/m/asistente` sin el asistente real no responde con reglas: sin
/// sesión lleva a entrar y regresa al asistente; con sesión y el asistente
/// apagado lleva a pedir la cotización a mano.
class _DesvioDelAsistente extends StatefulWidget {
  const _DesvioDelAsistente();

  @override
  State<_DesvioDelAsistente> createState() => _DesvioDelAsistenteState();
}

class _DesvioDelAsistenteState extends State<_DesvioDelAsistente> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (pedirCuenta(context, RM.asistente)) context.go(RM.solicitar);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Con API, una ruta directa a `/m/terminos` abre la landing y regresa.
class _TerminosEnLaLanding extends StatefulWidget {
  const _TerminosEnLaLanding();

  @override
  State<_TerminosEnLaLanding> createState() => _TerminosEnLaLandingState();
}

class _TerminosEnLaLandingState extends State<_TerminosEnLaLanding> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(abrirTerminos(context));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Rutas.inicio);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Cascarón con la barra inferior de la maqueta: iconos propios e insignias
/// (mensajes sin leer en Actividad, solicitudes nuevas en Trabajo).
class ShellMaqueta extends ConsumerWidget {
  const ShellMaqueta({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _iconos = <int, (IconData, IconData)>{
    1: (Icons.auto_awesome_outlined, Icons.auto_awesome),
    2: (Icons.work_outline, Icons.work),
    3: (Icons.handyman_outlined, Icons.handyman),
  };

  Widget? _icono(int rama, int n, {required bool seleccionado}) {
    final par = _iconos[rama];
    final base = par == null ? null : Icon(seleccionado ? par.$2 : par.$1);
    if (n <= 0) return base;
    return PulsoInsignia(
      valor: n,
      child: Badge(label: Text('$n'), child: base ?? const SizedBox.shrink()),
    );
  }

  /// Insignia de una pestaña. Con sesión y API salen del servidor
  /// (`GET /conversaciones/no-leidas` y `GET /tecnicos/me/solicitudes`); sin
  /// ellas, del estado de ejemplo. Solo el técnico pide sus solicitudes.
  int _insignia(WidgetRef ref, int rama) {
    final real = ref.watch(act.solicitudesRealesActivasProvider);
    if (rama == 2) {
      return real
          ? ref.watch(globoProvider.select((e) => e.total)) ?? 0
          : maq.unreadCount;
    }
    if (rama != ramaTrabajo) return 0;
    if (!real) return maq.pv.nuevasN;
    if (!ref.watch(esTecnicoProvider)) return 0;
    final pagina = ref.watch(solicitudesRecibidasProvider).value;
    return pagina == null ? 0 : pagina.items.where((s) => !s.yaCotizo).length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actividad = _insignia(ref, 2);
    final trabajo = _insignia(ref, ramaTrabajo);
    return ListenableBuilder(
      listenable: maq,
      builder: (context, _) => AppShell(
        navigationShell: navigationShell,
        // Al cambiar de pestaña la pantalla entra como en la maqueta.
        cuerpo: EntradaK(
          clave: navigationShell.currentIndex,
          child: navigationShell,
        ),
        iconoDe: (rama, {required seleccionado}) => _icono(
          rama,
          rama == 2
              ? actividad
              : rama == ramaTrabajo
              ? trabajo
              : 0,
          seleccionado: seleccionado,
        ),
        // En Inicio no hay globo, como en la maqueta: tapaba «Ver lista» y
        // «Ver dónde están los expertos» del panel del mapa (KNOCK-288). Los
        // no leídos siguen en la insignia de Actividad.
        globo: navigationShell.currentIndex == 0
            ? null
            : GloboReal(tecnico: navigationShell.currentIndex == ramaTrabajo),
      ),
    );
  }
}

/// Ganchos de la raíz de la app en modo maqueta.
abstract final class RaizMaqueta {
  /// Clave del mensajero que muestra los avisos de la maqueta.
  static final mensajero = mensajeroMaqueta;

  /// Conecta el estado simulado con el router y el idioma.
  static void preparar(GoRouter router, {required bool ingles}) {
    idiomaIngles = ingles;
    registrarIrA(router);
    registrarRutasTecnico(router);
  }

  /// Transiciones de página de la maqueta (desvanecer y deslizar).
  static ThemeData conTransiciones(ThemeData tema) =>
      tema.copyWith(pageTransitionsTheme: pageTransitionsKnock);

  /// Envuelve la app: avisos de la maqueta y el puente con los datos reales.
  ///
  /// Ya no lleva la franja fija «Datos de ejemplo» (spec 045, enmienda 2): la
  /// maqueta es la interfaz de la app y lo que aún no tiene endpoint se queda
  /// simulado sin rótulo.
  static Widget envolver(BuildContext context, Widget? child) => AvisosHost(
    messengerKey: mensajeroMaqueta,
    child: _PuenteDeDatos(child: child ?? const SizedBox.shrink()),
  );
}

/// Lleva a la maqueta los datos reales que ya tiene la app: el catálogo de
/// oficios (`GET /oficios`, spec 035) y, con sesión iniciada, las solicitudes
/// de la persona (`GET /solicitudes`, spec 015), cada una con su Reintentar.
class _PuenteDeDatos extends ConsumerStatefulWidget {
  const _PuenteDeDatos({required this.child});

  final Widget child;

  @override
  ConsumerState<_PuenteDeDatos> createState() => _PuenteDeDatosState();
}

class _PuenteDeDatosState extends ConsumerState<_PuenteDeDatos> {
  /// Escucha de las solicitudes reales; solo existe con sesión y API.
  ProviderSubscription<AsyncValue<List<act.Solicitud>>>? _solicitudes;

  @override
  void initState() {
    super.initState();
    maq.conEjemplos = normalizarUrlApi(ref.read(urlApiProvider)) == null;
    maq.reintentarOficios = () =>
        ref.read(oficiosControllerProvider.notifier).reintentar();
    maq.reintentarSolicitudes = () {
      if (_solicitudes == null) return;
      ref.read(act.solicitudesRealesControllerProvider.notifier).reintentar();
    };
    ref.listenManual(oficiosControllerProvider, (_, estado) {
      _aplicar(estado);
      // El catálogo ayuda a reconocer el oficio de cada solicitud.
      final s = _solicitudes;
      if (s != null) _aplicarSolicitudes(s.read());
    }, fireImmediately: true);
    ref.listenManual(
      act.solicitudesRealesActivasProvider,
      (_, activo) => _alternarSolicitudes(activo),
      fireImmediately: true,
    );
  }

  /// Empieza o deja de pedir las solicitudes según haya sesión y API. Sin
  /// ellas no se pide nada y la maqueta queda como estaba.
  void _alternarSolicitudes(bool activo) {
    if (!activo) {
      _solicitudes?.close();
      _solicitudes = null;
      scheduleMicrotask(
        () => maq.fijarSolicitudesReales(null, estado: CargaReal.inactiva),
      );
      return;
    }
    _solicitudes ??= ref.listenManual(
      act.solicitudesRealesControllerProvider,
      (_, estado) => _aplicarSolicitudes(estado),
      fireImmediately: true,
    );
  }

  /// Convierte las solicitudes en [Job] reales, de cualquier oficio.
  void _aplicarSolicitudes(AsyncValue<List<act.Solicitud>> estado) {
    final catalogo = {
      for (final o
          in ref.read(oficiosControllerProvider).value ?? const <Oficio>[])
        o.nombre.trim().toLowerCase(): o.clave,
    };
    final List<Job>? reales = estado.hasValue
        ? [
            for (final s in estado.requireValue)
              jobDeSolicitud(s, catalogo: catalogo),
          ]
        : null;
    final error = estado.hasError && !estado.hasValue;
    final carga = reales != null
        ? CargaReal.lista
        : error
        ? CargaReal.error
        : CargaReal.cargando;
    scheduleMicrotask(() => maq.fijarSolicitudesReales(reales, estado: carga));
  }

  /// Se difiere un instante: avisar a las pantallas durante el montaje o la
  /// construcción las haría reconstruirse a media construcción.
  void _aplicar(AsyncValue<List<Oficio>> estado) {
    final ids = estado.hasValue
        ? [
            for (final o in estado.requireValue)
              cats
                  .registrar(
                    o.clave,
                    o.nombre,
                    taller: o.modalidad == Modalidad.taller,
                  )
                  .id,
          ]
        : null;
    final error = estado.hasError && !estado.hasValue;
    scheduleMicrotask(
      () => maq.fijarOficios(error ? const [] : ids, error: error),
    );
  }

  @override
  void dispose() {
    _solicitudes?.close();
    maq.reintentarOficios = null;
    maq.reintentarSolicitudes = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
