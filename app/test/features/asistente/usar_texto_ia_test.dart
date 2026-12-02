// Spec 042 (enmienda 2026-12-01, usar el texto en los campos): «Usar en mi
// solicitud», «Usar borrador» y «Sugerir respuesta». Nada se envía solo. Solo
// datos ficticios.
import 'package:app/core/config/asistente_ia.dart';
import 'package:app/core/config/modo_maqueta.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/asistente/asistente.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:app/features/maqueta/cotizar_real.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/usar_texto_ia.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/trabajo/data/cotizar_repository_api.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/conversacion_falsa.dart';
import '../../soporte/cotizar_json.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_pantalla_con_api.dart';
import '../../soporte/preparar_maqueta.dart';

const _sugerencia = 'Claro, puedo pasar mañana a las 10.';

http.Response _turno(Object? _) => jsonOk({
  'categoria': 'plo',
  'mensaje': _sugerencia,
  'pideFoto': false,
  'seguridad': null,
  'origen': 'proveedor',
  'generadoPorIa': true,
});

List<Override> get _asistenteEncendido => [
  asistenteIaActivoProvider.overrideWithValue(true),
  solicitudesRealesActivasProvider.overrideWithValue(true),
];

BorradorCotizacionIa _borrador({num precio = 350}) => BorradorCotizacionIa(
  precioSugerido: precio,
  tiempoEstimado: '2 horas',
  dia: 'Lunes',
  nota: 'Incluye materiales',
  explicacion: 'Según el chat',
  deIa: true,
);

/// Sin canal ni contador: así no quedan temporizadores de reconexión.
class _GloboQuieto extends GloboController {
  @override
  EstadoGlobo build() => const EstadoGlobo();

  @override
  Future<void> reintentar() async {}

  @override
  Future<void> actualizar() async {}
}

String _primerCampo(WidgetTester tester) =>
    tester.widgetList<TextField>(find.byType(TextField)).first.controller!.text;

String _ultimoCampo(WidgetTester tester) =>
    tester.widgetList<TextField>(find.byType(TextField)).last.controller!.text;

void main() {
  prepararPruebasDeMaqueta();

  group('combinarTextoDeIa', () {
    test('CA_042_E03 reemplaza o agrega al final sin pasar del límite', () {
      String combinar(String actual, String nuevo, UsoDeTexto uso) =>
          combinarTextoDeIa(
            actual: actual,
            nuevo: nuevo,
            uso: uso,
            maximo: 500,
          );

      expect(combinar('Fuga', 'Sugerido', UsoDeTexto.reemplazar), 'Sugerido');
      expect(
        combinar('Fuga ', 'Sugerido', UsoDeTexto.agregar),
        'Fuga\nSugerido',
      );
      expect(combinar('', 'Sugerido', UsoDeTexto.agregar), 'Sugerido');
      expect(combinar('Fuga', 'x' * 600, UsoDeTexto.agregar), hasLength(500));
    });
  });

  group('solicitud (USO-01)', () {
    Future<ApiFalsa> abrir(WidgetTester tester) async {
      final api = ApiFalsa(_turno);
      await montarPantallaConApi(
        tester,
        api,
        const AsistenteChatReal(texto: 'Fuga de agua'),
        extra: _asistenteEncendido,
        rutas: [
          GoRoute(
            path: RM.solicitar,
            builder: (_, _) =>
                Scaffold(body: Text('solicitar:${maq.req?.desc}')),
          ),
        ],
      );
      await tocarElTexto(tester, 'Enviar');
      return api;
    }

    testWidgets('CA_042_E03 «Usar en mi solicitud» pone el texto en la '
        'descripción y no envía nada', (tester) async {
      final api = await abrir(tester);

      await tocarElTexto(tester, 'Usar en mi solicitud');

      expect(maq.req!.desc, _sugerencia);
      expect(find.text('solicitar:$_sugerencia'), findsOneWidget);
      expect(api.llamadas, ['POST asistente/conversaciones']);
    });

    testWidgets('CA_042_E03 con texto escrito pregunta y puede agregar', (
      tester,
    ) async {
      maq.startReq(desc: 'Fuga de agua');
      final api = await abrir(tester);

      await tocarElTexto(tester, 'Usar en mi solicitud');
      expect(find.text('Ya escribiste algo'), findsOneWidget);
      await tocarElTexto(tester, 'Agregar al final');

      expect(maq.req!.desc, 'Fuga de agua\n$_sugerencia');
      expect(api.llamadas, ['POST asistente/conversaciones']);
    });

    testWidgets('CA_042_E03 con texto escrito puede cancelar o reemplazar', (
      tester,
    ) async {
      maq.startReq(desc: 'Fuga de agua');
      await abrir(tester);

      await tocarElTexto(tester, 'Usar en mi solicitud');
      await tocarElTexto(tester, 'Cancelar');
      expect(maq.req!.desc, 'Fuga de agua');

      await tocarElTexto(tester, 'Usar en mi solicitud');
      await tocarElTexto(tester, 'Reemplazar');
      expect(maq.req!.desc, _sugerencia);
    });
  });

  group('cotización (USO-02)', () {
    Future<ApiFalsa> abrir(
      WidgetTester tester, {
      BorradorCotizacionIa? borrador,
    }) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = ApiFalsa((p) {
        if (p.ruta == 'tecnicos/me/cotizaciones') {
          return jsonOk({'items': <Object?>[], 'nextCursor': null});
        }
        if (p.ruta == 'cotizaciones/referencia-mercado') {
          return jsonOk({'origen': 'sin_datos'});
        }
        return jsonOk(detalleJson());
      });
      final c = await montarPantallaConApi(
        tester,
        api,
        const SingleChildScrollView(child: CotizarReal(solicitudId: 's1')),
        extra: [
          ..._asistenteEncendido,
          relojCotizarProvider.overrideWithValue(() => DateTime(2026, 11, 26)),
          cotizarRepositoryProvider.overrideWithValue(
            CotizarRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
          ),
        ],
      );
      if (borrador != null) {
        c.read(borradorParaCotizarProvider.notifier).guardar('s1', borrador);
        await asentarMaqueta(tester);
      }
      return api;
    }

    testWidgets('CA_042_E04 sin borrador guardado no hay «Usar borrador»', (
      tester,
    ) async {
      await abrir(tester);
      expect(find.text('Usar borrador'), findsNothing);
    });

    testWidgets('CA_042_E04 «Usar borrador» llena el formulario y no envía', (
      tester,
    ) async {
      final api = await abrir(tester, borrador: _borrador());

      await tocarElTexto(tester, 'Usar borrador');

      expect(_primerCampo(tester), '350');
      expect(find.text('Tiempo estimado: 2 horas'), findsOneWidget);
      expect(find.text('Reportar respuesta'), findsOneWidget);
      expect(api.peticiones.where((p) => p.metodo == 'POST'), isEmpty);
    });

    testWidgets('CA_042_E04 el precio respeta los topes de importe de la app', (
      tester,
    ) async {
      await abrir(tester, borrador: _borrador(precio: 999999));

      await tocarElTexto(tester, 'Usar borrador');

      expect(_primerCampo(tester), '200000');
      expect(
        find.text('El precio del borrador se ajustó a lo que permite la app.'),
        findsOneWidget,
      );
    });
  });

  group('chat (USO-03)', () {
    Future<(ConversacionFalsa, ApiFalsa)> abrir(
      WidgetTester tester, {
      bool conMensajes = true,
    }) async {
      final chat = ConversacionFalsa()
        ..actual = detalleFalso()
        ..primera = conMensajes
            ? [
                mensajeFalso(2, autorRol: 'cliente', texto: '¿Cuándo puede?'),
                mensajeFalso(1, texto: 'Hola, ya vi su solicitud'),
              ]
            : [];
      final api = ApiFalsa(_turno);
      await montarPantallaConApi(
        tester,
        api,
        const ConversacionReal(conversacionId: 'c1'),
        extra: [
          ..._asistenteEncendido,
          modoMaquetaProvider.overrideWithValue(true),
          lecturaDeConversacionProvider.overrideWithValue(chat),
          envioDeMensajesProvider.overrideWithValue(chat),
          conversacionesRepositoryProvider.overrideWithValue(
            ConversacionesDePrueba(),
          ),
          canalMensajesProvider.overrideWithValue(CanalDePrueba()),
          globoProvider.overrideWith(_GloboQuieto.new),
        ],
      );
      return (chat, api);
    }

    testWidgets('CA_042_E05 «Usar en el mensaje» lo pone en el campo y no lo '
        'envía hasta tocar Enviar', (tester) async {
      final (chat, api) = await abrir(tester);

      await tocarElTexto(tester, 'Sugerir respuesta');
      expect(find.text(_sugerencia), findsOneWidget);
      expect(chat.enviados, isEmpty);
      final pedido = api.peticiones.single.json['mensaje']! as String;
      expect(pedido, contains('Yo: ¿Cuándo puede?'));
      expect(pedido.length, lessThanOrEqualTo(1000));

      await tocarElTexto(tester, 'Usar en el mensaje');

      expect(_ultimoCampo(tester), _sugerencia);
      expect(chat.enviados, isEmpty);
      // USO-04: sigue pudiéndose reportar mientras no se envía.
      expect(find.text('Reportar respuesta'), findsOneWidget);

      await tester.tap(find.byTooltip('Enviar'));
      await asentarMaqueta(tester);
      expect(chat.enviados, [_sugerencia]);
      expect(find.text('Reportar respuesta'), findsNothing);
    });

    testWidgets('CA_042_E05 agrega al campo sin borrar lo que ya se escribió', (
      tester,
    ) async {
      await abrir(tester);
      await escribirEnCampo(tester, 0, 'Buenas tardes.');

      await tocarElTexto(tester, 'Sugerir respuesta');
      await tocarElTexto(tester, 'Usar en el mensaje');

      expect(_ultimoCampo(tester), 'Buenas tardes.\n$_sugerencia');
    });

    testWidgets('CA_042_E05 sin mensajes no se pide nada al asistente', (
      tester,
    ) async {
      final (_, api) = await abrir(tester, conMensajes: false);

      await tocarElTexto(tester, 'Sugerir respuesta');

      expect(
        find.text('Todavía no hay mensajes en los que basar una respuesta.'),
        findsOneWidget,
      );
      expect(api.peticiones, isEmpty);
    });
  });
}
