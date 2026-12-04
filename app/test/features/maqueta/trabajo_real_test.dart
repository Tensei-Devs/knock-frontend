// Spec 040 (CA-16, CA-18, CA-19, CA-27): «Trabajo» con la agenda real, «El
// cliente no estaba» y «Terminar servicio», contra una API falsa.
import 'dart:convert';

import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/espera_por_limite.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/actividad/actividad.dart';
import 'package:app/features/maqueta/terminar_servicio_real.dart';
import 'package:app/features/maqueta/trabajo_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/visita/data/acciones_visita_repository_api.dart';
import 'package:app/features/visita/visita_providers.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _url = 'https://api.knock.test';

class _Api {
  final peticiones = <http.Request>[];
  int estadoDeAccion = 200;
  int estadoDelResumen = 200;
  int estadoDePagina = 200;
  bool ausente = false;
  bool trabajoVacio = false;
  bool incluirSolicitud = false;
  String verificacion = 'verificada';
  String? motivoRechazo;

  late final cliente = MockClient((r) async {
    peticiones.add(r);
    final ruta = r.url.path;
    if (ruta.endsWith('/tecnicos/me/trabajo')) {
      final cursor = r.url.queryParameters['cursorTerminadas'];
      if (estadoDelResumen == 429) {
        return http.Response('{}', 429, headers: {'retry-after': '12'});
      }
      if (estadoDelResumen == 403) {
        return _json({'code': 'not_a_technician'}, 403);
      }
      if (estadoDelResumen != 200) return _json({}, estadoDelResumen);
      if (cursor != null && estadoDePagina != 200) {
        return _json({}, estadoDePagina);
      }
      return _json({
        'disponibleHoy': false,
        'verificacion': {'estado': verificacion},
        'nivel': {'clave': 'base', 'nombre': 'Nivel de prueba'},
        'proximasVisitas': [
          if (!trabajoVacio) ...[
            if (!ausente) _visita('v1', 'confirmada'),
            _visita('v2', 'en_curso'),
          ],
        ],
        'cotizacionesEnviadas': [
          if (!trabajoVacio)
            {
              'cotizacionId': 'c1',
              'solicitudId': 's1',
              'oficioNombre': 'Carpintería',
              'tipoPrecio': 'fijo',
              'precio': 100,
              'precioMin': null,
              'precioMax': null,
              'tope': 100,
              'estado': motivoRechazo == null ? 'enviada' : 'rechazada',
              'motivoRechazo': motivoRechazo,
              'enviadaEn': '2026-11-25T12:00:00Z',
            },
        ],
        'terminadas': {
          'items': [
            if (!trabajoVacio) _terminada('t1', 'Plomería'),
            if (cursor != null) _terminada('t2', 'Jardinería'),
          ],
          'nextCursor': cursor == null && !trabajoVacio
              ? 'pagina-siguiente'
              : null,
        },
        'resumen': {'trabajosTerminados': 2, 'calificacion': 4.5},
      }, 200);
    }
    if (ruta.endsWith('/tecnicos/me/solicitudes')) {
      return _json({
        'items': <Object>[
          if (incluirSolicitud)
            {
              'solicitudId': 'recibida-1',
              'oficio': {'nombre': 'Pintura'},
              'colonia': {'nombre': 'Colonia de muestra'},
              'descripcion': 'Pintar una reja',
              'dia': '2026-11-27',
              'franja': 'tarde',
              'yaCotizo': false,
              'recibidaEn': DateTime.now()
                  .subtract(const Duration(minutes: 8))
                  .toUtc()
                  .toIso8601String(),
              'fotos': [
                {'url': 'https://archivos.example.test/foto'},
              ],
              'direccion': 'Domicilio de prueba oculto',
              'cliente': {
                'nombre': 'Persona de prueba oculta',
                'telefono': 'Contacto de prueba oculto',
              },
            },
        ],
        'nextCursor': null,
      }, 200);
    }
    if (ruta.endsWith('/tecnicos/me')) {
      return _json({
        'id': 'tecnico-1',
        'nombre': 'Ricardo Ficticio',
        'oficios': ['plo'],
        'otroOficio': null,
        'atencion': 'domicilio',
        'radioKm': 5,
        'coloniaId': 'colonia-1',
        'nombreNegocio': null,
        'descripcion': null,
        'anios': null,
        'estado': 'activo',
        'verificacion': verificacion,
        'disponibleHoy': false,
        'creadoEn': '2026-11-01T00:00:00Z',
        'fotoUrl': null,
        'direccionTaller': null,
      }, 200);
    }
    if (estadoDeAccion != 200) return _json({}, estadoDeAccion);
    if (ruta.endsWith('/cancelar')) {
      return _json({
        'visitaId': 'v1',
        'estado': 'cancelada',
        'tardia': false,
      }, 200);
    }
    if (ruta.endsWith('/reprogramar')) {
      return _json({
        'fechaHora': (jsonDecode(r.body) as Map<String, Object?>)['fechaHora'],
        'propuestaPor': 'tecnico',
        'venceEn': '2026-12-30T12:00:00Z',
      }, 200);
    }
    if (ruta.endsWith('/cliente-ausente')) {
      ausente = true;
      return _json({
        'visitaId': 'v1',
        'estado': 'no_presentado',
        'quienFalto': 'cliente',
      }, 200);
    }
    return _json({
      'visitaId': 'v2',
      'estado': 'terminada',
      'terminadaEn': '2026-11-27T12:00:00Z',
    }, 200);
  });

  static http.Response _json(Object cuerpo, int estado) => http.Response(
    jsonEncode(cuerpo),
    estado,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  static Map<String, Object?> _visita(String id, String estado) => {
    'visitaId': id,
    'solicitudId': 's-$id',
    'estado': estado,
    'modalidad': 'domicilio',
    'cliente': {
      'colonia': 'Colonia ficticia',
      'nombre': 'Nombre privado ficticio',
      'telefono': 'Contacto privado ficticio',
    },
    'lugar': {'tipo': 'domicilio', 'direccion': 'Dirección ficticia'},
    'puedeLlegar': estado == 'confirmada',
    'dia': '2026-11-27',
    'hora': id == 'v1' ? '12:00' : '13:00',
    'precio': 100,
    'tope': 100,
  };

  static Map<String, Object?> _terminada(String id, String oficio) => {
    'solicitudId': id,
    'oficioNombre': oficio,
    'terminadaEn': '2026-11-27T12:00:00Z',
    'precio': null,
    'calificacion': 4.5,
  };

  Iterable<http.Request> get resumen =>
      peticiones.where((r) => r.url.path.endsWith('/tecnicos/me/trabajo'));

  List<Override> get overrides => [
    solicitudesRealesActivasProvider.overrideWithValue(true),
    urlApiProvider.overrideWithValue(_url),
    tokensInicialesProvider.overrideWithValue(
      const TokensSesion(accessToken: 'ficticio', refreshToken: 'ficticio'),
    ),
    transporteHttpProvider.overrideWithValue(
      ClienteConEspera(cliente, ahora: () => DateTime.utc(2026, 11, 29)),
    ),
    accionesVisitaRepositoryProvider.overrideWithValue(
      AccionesVisitaRepositoryApi(transporte: cliente, url: _url),
    ),
  ];
}

class _Mapas implements AbridorDeEnlaces {
  Uri? destino;

  @override
  Future<bool> abrir(Uri direccion) async {
    destino = direccion;
    return false;
  }
}

Future<void> _montar(
  WidgetTester tester,
  Widget pantalla, {
  required List<Override> overrides,
  Size pantallaDp = const Size(800, 1800),
  double escala = 1,
}) async {
  tester.view.physicalSize = pantallaDp;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/prueba',
    routes: [
      GoRoute(path: '/prueba', builder: (_, _) => pantalla),
      GoRoute(path: '/inicio', builder: (_, _) => const Text('en inicio')),
      GoRoute(
        path: '/m/tecnico/iniciar/:vid',
        builder: (_, s) => Text('llegar ${s.pathParameters['vid']}'),
      ),
      GoRoute(
        path: '/m/tecnico/verificacion',
        builder: (_, _) => const Text('en verificación'),
      ),
      GoRoute(path: '/trabajo', builder: (_, _) => const Text('en trabajo')),
      GoRoute(
        path: '/m/tecnico/cerrar/:vid',
        builder: (_, s) => Text('cerrar ${s.pathParameters['vid']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _terminar() => Scaffold(
  body: SingleChildScrollView(
    child: TerminarServicioReal(
      visitaId: 'v2',
      elegir: ({varias = true, max = 5}) async => ['foto.jpg'],
    ),
  ),
);

void main() {
  testWidgets('CA_040_27 Trabajo muestra la agenda real y sus acciones', (
    tester,
  ) async {
    await _montar(
      tester,
      const TrabajoSegunSesion(),
      overrides: _Api().overrides,
    );
    expect(find.text('Próximas visitas (2)'), findsOneWidget);
    // La hora grande a la izquierda y el día debajo, como en la maqueta.
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('Viernes 27'), findsNWidgets(2));
    // El encabezado azul con el nombre, el oficio y la modalidad del perfil,
    // y el interruptor dentro.
    expect(find.text('Hola, Ricardo'), findsOneWidget);
    expect(find.text('Plomería · A domicilio'), findsOneWidget);
    expect(find.text('No estás disponible hoy'), findsOneWidget);
    expect(find.text('El cliente no estaba'), findsOneWidget);
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(find.text('cerrar v2'), findsOneWidget);
  });

  testWidgets('CA_036_56 Trabajo: carga, falla y sin conexión con su texto y '
      'Reintentar', (tester) async {
    final api = _Api()..estadoDelResumen = 500;
    final l = lookupAppLocalizations(const Locale('es'));
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(find.text(l.opinionesReintentar), findsWidgets);
    expect(find.text('Próximas visitas'), findsNothing);

    api.estadoDelResumen = 200;
    await tester.tap(find.text(l.opinionesReintentar).first);
    await tester.pumpAndSettle();

    expect(find.text('Próximas visitas (2)'), findsOneWidget);
  });

  testWidgets('CA_036_56 Trabajo sin visitas lo dice y Reintentar vuelve a '
      'pedir el resumen', (tester) async {
    final api = _Api()..trabajoVacio = true;
    final l = lookupAppLocalizations(const Locale('es'));
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(find.text(l.trabajoVisitasVacio), findsOneWidget);

    api.trabajoVacio = false;
    await tester.tap(find.text(l.opinionesReintentar));
    await tester.pumpAndSettle();

    expect(api.resumen, hasLength(2));
    expect(find.text(l.trabajoVisitasVacio), findsNothing);
  });

  testWidgets('CA_040_16 fuera de la ventana lo explica y no cierra la hoja', (
    tester,
  ) async {
    final api = _Api()..estadoDeAccion = 409;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    await tester.tap(find.text('El cliente no estaba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar que no estaba'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ahora no se puede registrar: solo dentro de la ventana de la cita.',
      ),
      findsOneWidget,
    );

    api.estadoDeAccion = 200;
    await tester.tap(find.text('Registrar que no estaba'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar que no estaba'), findsNothing);
    expect(api.resumen, hasLength(2));
    expect(find.text('El cliente no estaba'), findsNothing);
  });

  testWidgets('CA_019_01 y CA_019_11 resumen generado y terminadas paginadas', (
    tester,
  ) async {
    final api = _Api()..estadoDePagina = 503;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);

    expect(api.resumen.single.url.queryParameters, {'limit': '20'});
    expect(api.resumen.single.headers['authorization'], 'Bearer ficticio');
    expect(
      api.peticiones.where((r) => r.url.path.endsWith('/agenda')),
      isEmpty,
    );
    expect(find.text('Colonia ficticia'), findsNWidgets(2));
    expect(find.text('Dirección ficticia'), findsNWidgets(2));
    expect(find.text('Carpintería'), findsOneWidget);
    expect(find.text('Nivel: Nivel de prueba'), findsOneWidget);
    // Los tres contadores de la maqueta con lo que manda el servidor.
    expect(find.text('trabajos terminados'), findsOneWidget);
    expect(find.text('cotizaciones enviadas'), findsOneWidget);
    expect(find.textContaining('Calificación: 4'), findsOneWidget);
    expect(find.text('Plomería'), findsNothing);

    final terminadas = find.text('Terminadas');
    await tester.ensureVisible(terminadas);
    await tester.tap(terminadas);
    await tester.pumpAndSettle();
    final cargar = find.text('Cargar más');
    await tester.ensureVisible(cargar);
    await tester.tap(cargar);
    await tester.pumpAndSettle();
    expect(api.resumen.last.url.queryParameters, {
      'cursorTerminadas': 'pagina-siguiente',
      'limit': '20',
    });
    expect(find.text('Plomería'), findsOneWidget);
    expect(find.text('Jardinería'), findsNothing);

    api.estadoDePagina = 200;
    final reintentar = find.descendant(
      of: find.byType(ExpansionTile),
      matching: find.text('Reintentar'),
    );
    await tester.ensureVisible(reintentar);
    await tester.tap(reintentar);
    await tester.pumpAndSettle();
    expect(find.text('Plomería'), findsOneWidget);
    expect(find.text('Jardinería'), findsOneWidget);
    expect(find.text('Cargar más'), findsNothing);
    expect(api.resumen, hasLength(3));
  });

  testWidgets('CA_019_09 CA_019_17 el error del resumen no oculta la bandeja', (
    tester,
  ) async {
    final api = _Api()..estadoDelResumen = 503;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(find.text('Próximas visitas'), findsNothing);
    expect(find.text('Solicitudes nuevas'), findsOneWidget);
    expect(find.text('Terminadas'), findsNothing);
    expect(find.text('Reintentar'), findsWidgets);
    expect(
      find.text(
        'Algo salió mal de nuestro lado. Intenta de nuevo.',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA_019_10 redirige a Inicio ante not_a_technician', (
    tester,
  ) async {
    final api = _Api()..estadoDelResumen = 403;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(find.text('en inicio'), findsOneWidget);
    expect(find.text('Dirección ficticia'), findsNothing);
  });

  testWidgets('CA_019_12 el resumen respeta Retry-After sin reenvío', (
    tester,
  ) async {
    final api = _Api()..estadoDelResumen = 429;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(
      find.text(
        'Hiciste muchos intentos. Espera 12 segundos.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    final reintentar = find.text('Reintentar').first;
    await tester.tap(reintentar);
    await tester.pumpAndSettle();
    expect(api.resumen, hasLength(1));
  });

  testWidgets('CA_019_05 CA_019_06 CA_019_07 dirección y acciones de visita', (
    tester,
  ) async {
    final api = _Api();
    final mapas = _Mapas();
    await _montar(
      tester,
      const TrabajoSegunSesion(),
      overrides: [
        ...api.overrides,
        abridorDeEnlacesProvider.overrideWithValue(mapas),
      ],
    );
    expect(find.text('Nombre privado ficticio'), findsNothing);
    expect(find.text('Contacto privado ficticio'), findsNothing);
    final enlace = find.text('Cómo llegar').first;
    await tester.ensureVisible(enlace);
    await tester.tap(enlace);
    await tester.pumpAndSettle();
    expect(
      mapas.destino.toString(),
      'https://www.google.com/maps/search/?api=1&query=Direcci%C3%B3n%20ficticia',
    );
    expect(find.text('Dirección ficticia'), findsNWidgets(2));

    final llegada = find.text('Ya llegué');
    await tester.ensureVisible(llegada);
    await tester.tap(llegada);
    await tester.pumpAndSettle();
    expect(find.text('llegar v1'), findsOneWidget);
    expect(api.peticiones.where((r) => r.method != 'GET'), isEmpty);
  });

  testWidgets('CA_019_08 CA_019_13 estados vacíos y verificación pendiente', (
    tester,
  ) async {
    final api = _Api()
      ..trabajoVacio = true
      ..verificacion = 'sin_verificar';
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(
      find.text('Cuando te elijan, tus visitas aparecerán aquí'),
      findsOneWidget,
    );
    expect(find.text('Aquí verás las cotizaciones que envíes'), findsOneWidget);
    final seccion = find.text('Terminadas');
    await tester.ensureVisible(seccion);
    await tester.tap(seccion);
    await tester.pumpAndSettle();
    expect(find.text('Aquí verás tus trabajos terminados'), findsOneWidget);
    expect(find.text('Cargar más'), findsNothing);

    final verificacion = find.text('Mi verificación');
    await tester.ensureVisible(verificacion);
    await tester.tap(verificacion);
    await tester.pumpAndSettle();
    expect(find.text('en verificación'), findsOneWidget);
  });

  testWidgets(
    'CA_025_15 la cotización distingue cancelación sin mostrar el código',
    (tester) async {
      final api = _Api()..motivoRechazo = 'request_cancelled';
      await _montar(
        tester,
        const TrabajoSegunSesion(),
        overrides: api.overrides,
      );
      expect(find.text('Cancelada por el cliente'), findsOneWidget);
      expect(find.text('request_cancelled'), findsNothing);
    },
  );

  testWidgets('CA_019_02 la bandeja muestra fotos sin datos de contacto', (
    tester,
  ) async {
    final api = _Api()..incluirSolicitud = true;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    expect(find.text('Pintar una reja'), findsOneWidget);
    expect(find.text('Solicitudes nuevas (1)'), findsOneWidget);
    expect(find.text('Nueva'), findsOneWidget);
    expect(find.text('Hace 8 min'), findsOneWidget);
    expect(find.text('Pintura'), findsOneWidget);
    expect(find.textContaining('Colonia de muestra · '), findsOneWidget);
    expect(
      find.text(
        'Solo ves la colonia. La dirección exacta aparece cuando el cliente '
        'acepta tu cotización.',
      ),
      findsOneWidget,
    );
    expect(find.text('1 foto'), findsOneWidget);
    expect(find.text('Domicilio de prueba oculto'), findsNothing);
    expect(find.text('Persona de prueba oculta'), findsNothing);
    expect(find.text('Contacto de prueba oculto'), findsNothing);
  });

  testWidgets(
    'CA_019_14 visitas y paginación conservan sus controles al 200 %',
    (tester) async {
      final semantica = tester.ensureSemantics();
      try {
        await _montar(
          tester,
          const TrabajoSegunSesion(),
          overrides: _Api().overrides,
          pantallaDp: const Size(320, 640),
          escala: 2,
        );
        for (final etiqueta in ['Cómo llegar', 'Ya llegué', 'Terminadas']) {
          final control = find
              .bySemanticsLabel(etiqueta, skipOffstage: false)
              .first;
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          expect(tester.getSize(control).height, greaterThanOrEqualTo(48));
        }
        await tester.tap(find.text('Terminadas'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Cargar más'));
        expect(find.bySemanticsLabel('Cargar más'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantica.dispose();
      }
    },
  );

  testWidgets('KNOCK-288 CA_040_27 el técnico cancela una visita desde '
      'Trabajo con un motivo suyo y se queda en Trabajo', (tester) async {
    final api = _Api();
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    await tester.tap(find.text('Cancelar el servicio'));
    await tester.pumpAndSettle();
    // Los motivos del cliente no se ofrecen al técnico.
    expect(find.text('Encontré otra opción'), findsNothing);
    await tester.tap(find.text('Cambié de planes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, cancelar'));
    await tester.pumpAndSettle();
    final envio = api.peticiones.lastWhere((r) => r.method == 'POST');
    expect(envio.url.path, endsWith('/visitas/v1/cancelar'));
    expect(jsonDecode(envio.body), {'motivo': 'Cambié de planes'});
    expect(find.text('Sí, cancelar'), findsNothing);
    expect(find.text('Próximas visitas (2)'), findsOneWidget);
  });

  testWidgets('KNOCK-288 CA_040_27 el técnico propone otra fecha desde '
      'Trabajo', (tester) async {
    final api = _Api();
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    await tester.tap(find.text('Reprogramar la cita'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar cambio'));
    await tester.pumpAndSettle();
    final envio = api.peticiones.lastWhere((r) => r.method == 'POST');
    expect(envio.url.path, endsWith('/visitas/v1/reprogramar'));
    // Se envió: la hoja se cierra.
    expect(find.text('Enviar cambio'), findsNothing);
  });

  testWidgets('CA_040_31 «El cliente no estaba» sin conexión se puede '
      'reintentar', (tester) async {
    final api = _Api()..estadoDeAccion = 503;
    await _montar(tester, const TrabajoSegunSesion(), overrides: api.overrides);
    await tester.tap(find.text('El cliente no estaba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar que no estaba'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No pudimos conectar con Knock'),
      findsOneWidget,
    );
    api.estadoDeAccion = 200;
    await tester.tap(find.text('Registrar que no estaba'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar que no estaba'), findsNothing);
  });

  testWidgets('CA_040_32 terminar sin conexión conserva lo escrito y se puede '
      'reintentar', (tester) async {
    final api = _Api()..estadoDeAccion = 503;
    await _montar(
      tester,
      _terminar(),
      overrides: [
        ...api.overrides,
        subidaDeFotosActivaProvider.overrideWithValue(true),
        subidaDeFotoDeTrabajoProvider.overrideWithValue((_) async => 'a' * 32),
      ],
    );
    await tester.tap(find.byType(AddPhoto));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Cambié la llave');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No pudimos conectar con Knock'),
      findsOneWidget,
    );
    expect(find.text('Cambié la llave'), findsOneWidget);
    api.estadoDeAccion = 200;
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(find.text('en trabajo'), findsOneWidget);
  });

  testWidgets('con la subida apagada no deja terminar', (tester) async {
    final api = _Api();
    await _montar(tester, _terminar(), overrides: api.overrides);
    expect(
      find.textContaining('La subida de fotos todavía no está disponible'),
      findsOneWidget,
    );
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(api.peticiones, isEmpty);
  });

  testWidgets('CA_040_19 conserva lo escrito si falla y no repite la subida', (
    tester,
  ) async {
    final api = _Api()..estadoDeAccion = 409;
    final subidas = <String>[];
    await _montar(
      tester,
      _terminar(),
      overrides: [
        ...api.overrides,
        subidaDeFotosActivaProvider.overrideWithValue(true),
        subidaDeFotoDeTrabajoProvider.overrideWithValue((ruta) async {
          subidas.add(ruta);
          return 'a' * 32;
        }),
      ],
    );
    await tester.tap(find.byType(AddPhoto));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Cambié la llave');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(
      find.text('Esta visita no está en curso: no se puede terminar.'),
      findsOneWidget,
    );
    expect(find.text('Cambié la llave'), findsOneWidget);

    api.estadoDeAccion = 200;
    await tester.tap(find.text('Terminar servicio'));
    await tester.pumpAndSettle();
    expect(find.text('en trabajo'), findsOneWidget);
    expect(subidas, ['foto.jpg']);
    expect(jsonDecode(api.peticiones.last.body), {
      'descripcion': 'Cambié la llave',
      'recomendacion': null,
      'fotos': ['a' * 32],
    });
  });
}
