// Spec 042 (§7, tareas T-10 a T-14): las entradas que abren las pantallas del
// asistente. Chat del técnico, «Cotizar» e «Iniciar trabajo». Solo datos
// ficticios.
import 'package:app/core/config/asistente_ia.dart';
import 'package:app/core/config/modo_maqueta.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:app/features/maqueta/cotizar_real.dart';
import 'package:app/features/maqueta/fachada_maqueta.dart';
import 'package:app/features/maqueta/llegada_real.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/trabajo/data/cotizar_repository_api.dart';
import 'package:app/features/trabajo/data/llegada_repository_api.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/conversacion_falsa.dart';
import '../../soporte/cotizar_json.dart';
import '../../soporte/llegada_json.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _resumen = 'Resumen de la conversación';
const _borrador = 'Borrador de cotización';
const _rango = 'Rango de precio';
const _bitacora = 'Bitácora del trabajo';

class _ResumenFalso implements ResumenTrabajoRepository {
  _ResumenFalso({this.visitaId = visitaDeLlegadaId, this.falla = false});

  final String visitaId;
  final bool falla;
  var consultas = 0;

  @override
  Future<ResumenDeTrabajo> consultar({
    String? cursor,
    Future<void>? cancelar,
  }) async {
    consultas++;
    if (falla) throw Exception('sin resumen');
    return (
      disponibleHoy: true,
      verificacion: 'verificada',
      nivel: null,
      visitas: [
        (
          id: visitaId,
          solicitudId: 's1',
          dia: DateTime(2026, 11, 27),
          hora: '16:00',
          modalidad: 'domicilio',
          estado: 'confirmada',
          colonia: 'Centro',
          direccion: null,
          precio: 400,
          tope: 500,
          puedeLlegar: true,
        ),
      ],
      cotizaciones: const <CotizacionEnviada>[],
      terminadas: (items: const <TrabajoTerminado>[], siguiente: null),
      trabajosTerminados: 0,
      calificacion: null,
    );
  }
}

/// El interruptor encendido a la fuerza; con `null` manda el valor con el que
/// se compiló (`--dart-define=ASISTENTE_IA=...`).
List<Override> _interruptor(bool? encendido) => [
  if (encendido != null) asistenteIaActivoProvider.overrideWithValue(encendido),
  solicitudesRealesActivasProvider.overrideWithValue(true),
  conSesion(),
];

/// Monta [pantalla] en `/`. Lo demás cae en una pantalla que dice la ruta.
Future<GoRouter> _montar(
  WidgetTester tester,
  Widget pantalla,
  List<Override> overrides, {
  Locale idioma = const Locale('es'),
}) async {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => pantalla)],
    errorBuilder: (_, s) => Scaffold(body: Text('ruta ${s.uri.path}')),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await asentarMaqueta(tester);
  return router;
}

Future<void> _chat(
  WidgetTester tester, {
  String rol = 'tecnico',
  String estado = 'abierta',
  bool? encendido = true,
  bool maqueta = true,
  Locale idioma = const Locale('es'),
}) async {
  final api = ConversacionFalsa()
    ..actual = detalleFalso(rol: rol, estado: estado);
  await _montar(tester, const ConversacionReal(conversacionId: 'c1'), [
    ..._interruptor(encendido),
    modoMaquetaProvider.overrideWithValue(maqueta),
    lecturaDeConversacionProvider.overrideWithValue(api),
    envioDeMensajesProvider.overrideWithValue(api),
    conversacionesRepositoryProvider.overrideWithValue(
      ConversacionesDePrueba(),
    ),
    canalMensajesProvider.overrideWithValue(CanalDePrueba()),
  ], idioma: idioma);
}

ApiFalsa _apiCotizar({String oficioClave = 'plomeria'}) => ApiFalsa((p) {
  if (p.ruta == 'tecnicos/me/cotizaciones') {
    return jsonOk({'items': <Object?>[], 'nextCursor': null});
  }
  if (p.ruta == 'cotizaciones/referencia-mercado') {
    return jsonOk({'origen': 'sin_datos'});
  }
  return jsonOk({
    ...detalleJson(),
    'oficio': {'clave': oficioClave, 'nombre': 'Plomería'},
  });
});

Future<void> _cotizar(
  WidgetTester tester, {
  bool? encendido = true,
  String oficioClave = 'plomeria',
}) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = _apiCotizar(oficioClave: oficioClave);
  await _montar(
    tester,
    const Scaffold(
      body: SingleChildScrollView(child: CotizarReal(solicitudId: 's1')),
    ),
    [
      ..._interruptor(encendido),
      tokensInicialesProvider.overrideWithValue(tokensA),
      relojCotizarProvider.overrideWithValue(() => DateTime(2026, 11, 26)),
      cotizarRepositoryProvider.overrideWithValue(
        CotizarRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
      ),
    ],
  );
}

Future<void> _llegada(
  WidgetTester tester,
  _ResumenFalso resumen, {
  bool? encendido = true,
  String estado = 'confirmada',
}) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiFalsa((_) => jsonOk(visitaTecnicoJson(estado: estado)));
  await _montar(
    tester,
    const Scaffold(
      body: SingleChildScrollView(
        child: LlegadaReal(visitaId: visitaDeLlegadaId),
      ),
    ),
    [
      ..._interruptor(encendido),
      llegadaRepositoryProvider.overrideWithValue(
        LlegadaRepositoryApi(transporte: api.transporte, url: urlApiPrueba),
      ),
      resumenTrabajoRepositoryProvider.overrideWithValue(resumen),
    ],
  );
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta();

  group('chat del técnico (ASI-02, ASI-03 y ASI-05)', () {
    for (final (texto, destino) in [
      (_resumen, '/m/tecnico/asistente/resumen/c1'),
      (_borrador, '/m/tecnico/asistente/borrador/c1'),
      // La bitácora es de la solicitud, no de la conversación.
      (_bitacora, '/m/tecnico/asistente/bitacora/s1'),
    ]) {
      testWidgets('CA_042_21 «$texto» abre su pantalla', (tester) async {
        await _chat(tester);
        await _tocar(tester, texto);
        expect(find.text('ruta $destino'), findsOneWidget);
      });
    }

    // El texto de una conversación cerrada no se entrega al asistente
    // (backend 052, enmienda 2026-11-30); la bitácora es de la solicitud.
    testWidgets('en una conversación cerrada solo queda la bitácora', (
      tester,
    ) async {
      await _chat(tester, estado: 'cerrada');
      expect(find.text(_resumen), findsNothing);
      expect(find.text(_borrador), findsNothing);
      expect(find.text(_bitacora), findsOneWidget);
    });

    testWidgets('el cliente no las ve', (tester) async {
      await _chat(tester, rol: 'cliente');
      for (final texto in [_resumen, _borrador, _bitacora]) {
        expect(find.text(texto), findsNothing);
      }
    });

    testWidgets('con el interruptor apagado no aparecen', (tester) async {
      await _chat(tester, encendido: false);
      for (final texto in [_resumen, _borrador, _bitacora]) {
        expect(find.text(texto), findsNothing);
      }
    });

    testWidgets('sin la maqueta no hay rutas y no aparecen', (tester) async {
      await _chat(tester, maqueta: false);
      expect(find.text(_resumen), findsNothing);
    });

    testWidgets('CA_042_26 salen en inglés', (tester) async {
      await _chat(tester, idioma: const Locale('en'));
      expect(find.text('Conversation summary'), findsOneWidget);
      expect(find.text('Quote draft'), findsOneWidget);
      expect(find.text('Job log'), findsOneWidget);
    });

    testWidgets('CA_042_27 a 320 dp y 200 % no se desbordan y miden 48 dp', (
      tester,
    ) async {
      fijarPantalla(tester, escalaDeTexto: 2);
      await _chat(tester);
      expect(tester.takeException(), isNull);
      for (final texto in [_resumen, _borrador, _bitacora]) {
        final ficha = find.widgetWithText(ActionChip, texto);
        expect(tester.getSize(ficha).height, greaterThanOrEqualTo(48));
      }
    });
  });

  group('«Cotizar» (ASI-04)', () {
    testWidgets('CA_042_23 abre el rango del oficio y del tipo elegido', (
      tester,
    ) async {
      await _cotizar(tester);
      await _tocar(tester, _rango);
      expect(
        find.text('ruta /m/tecnico/asistente/rango/plomeria/fijo'),
        findsOneWidget,
      );
    });

    testWidgets('CA_042_23 al elegir otro tipo cambia la consulta', (
      tester,
    ) async {
      await _cotizar(tester);
      await _tocar(tester, 'Rango');
      await _tocar(tester, _rango);
      expect(
        find.text('ruta /m/tecnico/asistente/rango/plomeria/rango'),
        findsOneWidget,
      );
    });

    testWidgets('sin clave de oficio no se ofrece', (tester) async {
      await _cotizar(tester, oficioClave: '');
      expect(find.text(_rango), findsNothing);
    });

    testWidgets('con el interruptor apagado no se ofrece', (tester) async {
      await _cotizar(tester, encendido: false);
      expect(find.text(_rango), findsNothing);
    });
  });

  group('«Iniciar trabajo» (ASI-06)', () {
    for (final estado in ['confirmada', 'en_curso']) {
      testWidgets('CA_042_25 con la visita $estado abre la bitácora', (
        tester,
      ) async {
        await _llegada(tester, _ResumenFalso(), estado: estado);
        await _tocar(tester, _bitacora);
        expect(
          find.text('ruta /m/tecnico/asistente/bitacora/s1'),
          findsOneWidget,
        );
      });
    }

    testWidgets('si la visita no está en el resumen no se ofrece', (
      tester,
    ) async {
      await _llegada(tester, _ResumenFalso(visitaId: 'otra'));
      expect(find.text(_bitacora), findsNothing);
      expect(find.text('Ya llegué'), findsOneWidget);
    });

    testWidgets('si el resumen falla, la llegada sigue igual', (tester) async {
      await _llegada(tester, _ResumenFalso(falla: true));
      expect(find.text(_bitacora), findsNothing);
      expect(find.text('Ya llegué'), findsOneWidget);
    });

    testWidgets('con el interruptor apagado no pide el resumen', (
      tester,
    ) async {
      final resumen = _ResumenFalso();
      await _llegada(tester, resumen, encendido: false);
      expect(find.text(_bitacora), findsNothing);
      expect(resumen.consultas, 0);
    });
  });

  // Compilación: sin sustituir el interruptor. Con
  // `--dart-define=ASISTENTE_IA=true` las entradas están; sin él, no.
  group('según --dart-define=ASISTENTE_IA', () {
    final esperado = asistenteIaDeCompilacion ? findsOneWidget : findsNothing;

    testWidgets('chat del técnico', (tester) async {
      await _chat(tester, encendido: null);
      expect(find.text(_resumen), esperado);
      expect(find.text(_borrador), esperado);
      expect(find.text(_bitacora), esperado);
    });

    testWidgets('«Cotizar»', (tester) async {
      await _cotizar(tester, encendido: null);
      expect(find.text(_rango), esperado);
    });

    testWidgets('«Iniciar trabajo»', (tester) async {
      await _llegada(tester, _ResumenFalso(), encendido: null);
      expect(find.text(_bitacora), esperado);
    });
  });

  test('las cuatro rutas existen bajo /m', () {
    final router = GoRouter(routes: [rutaMaqueta()]);
    addTearDown(router.dispose);
    for (final ruta in [
      '/m/tecnico/asistente/resumen/c1',
      '/m/tecnico/asistente/borrador/c1',
      '/m/tecnico/asistente/rango/plomeria/fijo',
      '/m/tecnico/asistente/bitacora/s1',
    ]) {
      final encontrada = router.configuration.findMatch(Uri.parse(ruta));
      expect(encontrada.isError, isFalse, reason: ruta);
      expect(
        encontrada.last.route.path,
        startsWith('tecnico/asistente/'),
        reason: ruta,
      );
    }
  });
}
