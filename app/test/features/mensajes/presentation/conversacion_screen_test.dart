// Spec 047: la pantalla de la conversación, y spec 052: bloquear desde el
// chat. Solo datos ficticios.
import 'dart:async';

import 'package:app/core/config/bloqueo_en_chat.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/features/maqueta/boton_conversacion.dart';
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:app/features/maqueta/conversaciones_reales.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/reportes/data/reportes_repository_api.dart';
import 'package:app/features/reportes/reportes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../../soporte/api_falsa.dart';
import '../../../soporte/conversacion_falsa.dart';
import '../../../soporte/mensajes_falsos.dart';
import '../../../soporte/pantalla_maqueta.dart';

class _GloboCaido extends GloboController {
  @override
  EstadoGlobo build() => const EstadoGlobo(sinConexion: true);

  @override
  Future<void> reintentar() async {}
}

Future<void> _montar(
  WidgetTester tester,
  ConversacionFalsa api, {
  String? tecnicoId,
  Locale idioma = const Locale('es'),
  Widget? inicio,
  GloboController Function()? globo,
  ApiFalsa? bloqueos,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            inicio ??
            ConversacionReal(conversacionId: 'c1', tecnicoId: tecnicoId),
      ),
      GoRoute(
        path: '/conversaciones/:id',
        builder: (_, s) => Scaffold(body: Text('abierta ${s.uri}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        lecturaDeConversacionProvider.overrideWithValue(api),
        envioDeMensajesProvider.overrideWithValue(api),
        conversacionesRepositoryProvider.overrideWithValue(
          ConversacionesDePrueba(),
        ),
        canalMensajesProvider.overrideWithValue(CanalDePrueba()),
        if (globo != null) globoProvider.overrideWith(globo),
        if (bloqueos != null) ...[
          bloqueoEnChatActivoProvider.overrideWithValue(true),
          bloqueosDeChatRepositoryProvider.overrideWithValue(
            ReportesRepositoryApi(
              transporte: bloqueos.cliente,
              url: urlApiPrueba,
            ),
          ),
        ],
      ],
      child: MaterialApp.router(
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late ConversacionFalsa api;

  setUp(() {
    api = ConversacionFalsa()
      ..primera = [
        mensajeFalso(2, autorRol: 'cliente', texto: 'Mañana a las diez'),
        mensajeFalso(1, texto: '¿Qué día le acomoda?'),
      ];
  });

  testWidgets('CA_047_03 muestra contraparte, servicio, aviso y los mensajes '
      'en orden, con el autor escrito', (tester) async {
    await _montar(tester, api);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Plomería'), findsOneWidget);
    expect(find.text('No pagues por adelantado.'), findsOneWidget);
    final antiguo = find.text('¿Qué día le acomoda?');
    final reciente = find.text('Mañana a las diez');
    expect(
      tester.getTopLeft(antiguo).dy,
      lessThan(tester.getTopLeft(reciente).dy),
    );
    expect(find.textContaining('Tú · '), findsOneWidget);
    expect(find.textContaining('Ana · '), findsOneWidget);
  });

  testWidgets('CA_047_04 al pedir anteriores usa el cursor sin '
      'duplicar', (tester) async {
    api.siguiente = 'p2';
    api.anteriores['p2'] = PaginaDeMensajes(
      items: [
        mensajeFalso(1),
        mensajeFalso(0, texto: 'El primero'),
      ],
    );
    await _montar(tester, api);
    await tester.tap(find.text('Ver mensajes anteriores'));
    await tester.pumpAndSettle();
    expect(find.text('El primero'), findsOneWidget);
    expect(api.cursores, [null, 'p2']);
  });

  testWidgets('CA_047_05 envía lo escrito y vacía el campo', (tester) async {
    await _montar(tester, api);
    await tester.enterText(find.byType(TextField), 'Sí, está bien');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
    expect(api.enviados, ['Sí, está bien']);
    expect(find.text('Sí, está bien'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets('CA_047_06 una falla conserva lo escrito y no reintenta '
      'sola', (tester) async {
    api.errorAlEnviar = const ModeracionNoDisponibleFailure();
    await _montar(tester, api);
    await tester.enterText(find.byType(TextField), 'Hola');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
    expect(find.text('Hola'), findsOneWidget);
    expect(
      find.text(
        'No pudimos enviar el mensaje. Intenta de nuevo en un momento.',
      ),
      findsOneWidget,
    );
    expect(api.enviados, ['Hola']);
  });

  testWidgets('CA_047_08 avisa cuando el servidor ocultó un '
      'contacto', (tester) async {
    api.primera = [mensajeFalso(1, contactoOculto: true)];
    await _montar(tester, api);
    expect(
      find.text(
        'El número se comparte al elegir una cotización; te sugerimos no '
        'compartirlo antes.',
      ),
      findsOneWidget,
    );
  });

  const cierres = {
    'request_cancelled':
        'La solicitud se canceló; la conversación está '
        'cerrada.',
    'request_expired': 'La solicitud venció; la conversación está cerrada.',
    'other_quote_chosen':
        'Se eligió otra cotización; la conversación está '
        'cerrada.',
    'dismissed': 'La solicitud se descartó; la conversación está cerrada.',
    'service_finished': 'La conversación está cerrada.',
  };
  for (final MapEntry(key: motivo, value: texto) in cierres.entries) {
    testWidgets('CA_047_09 cerrada por $motivo: se lee, sin campo ni '
        'respuestas rápidas', (tester) async {
      api.actual = detalleFalso(estado: 'cerrada', motivoCierre: motivo);
      await _montar(tester, api);
      expect(find.text(texto), findsOneWidget);
      expect(find.text('Mañana a las diez'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(ActionChip), findsNothing);
    });
  }

  testWidgets('CA_047_12 con el canal caído lo dice, «Actualizar» relee y se '
      'puede enviar', (tester) async {
    await _montar(tester, api, globo: _GloboCaido.new);
    expect(find.text('Sin conexión en vivo'), findsOneWidget);
    final antes = api.cursores.length;
    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(api.cursores.length, antes + 1);
    await tester.enterText(find.byType(TextField), 'Sigo aquí');
    await tester.pump();
    await tester.tap(find.byTooltip('Enviar'));
    await tester.pumpAndSettle();
    expect(api.enviados, ['Sigo aquí']);
  });

  testWidgets('CA_047_13 una ajena o inexistente solo dice que no está '
      'disponible', (tester) async {
    api.errorDeLectura = const NoEncontradoFailure();
    await _montar(tester, api);
    expect(find.text('Esta conversación ya no está disponible.'), findsOne);
    expect(find.byType(TextField), findsNothing);
  });

  final porRol = {
    'técnico': (detalleFalso(rol: 'tecnico'), 'Llevo los materiales'),
    'cliente sin visita': (detalleFalso(), '¿Cuándo puede venir?'),
    'cliente con visita': (
      detalleFalso(visitaId: 'v1'),
      '¿Ya viene en camino?',
    ),
  };
  for (final MapEntry(key: caso, value: (detalle, rapida)) in porRol.entries) {
    testWidgets('CA_047_14 respuestas rápidas de $caso se envían como un '
        'mensaje', (tester) async {
      api.actual = detalle;
      await _montar(tester, api);
      await tester.ensureVisible(find.text(rapida));
      await tester.pumpAndSettle();
      await tester.tap(find.text(rapida));
      await tester.pumpAndSettle();
      expect(api.enviados, [rapida]);
    });
  }

  testWidgets('CA_047_15 sin técnico conocido ni visita no hay menú', (
    tester,
  ) async {
    await _montar(tester, api);
    expect(find.byTooltip('Más opciones'), findsNothing);
  });

  testWidgets('CA_047_15 el cliente con visita puede reportar y bloquear; el '
      'perfil solo con técnico conocido', (tester) async {
    api.actual = detalleFalso(visitaId: 'v1');
    await _montar(tester, api);
    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    expect(find.text('Reportar'), findsOneWidget);
    expect(find.text('Bloquear'), findsOneWidget);
    expect(find.text('Ver su perfil'), findsNothing);
  });

  testWidgets('CA_047_15 con el técnico conocido ofrece «Ver su perfil»', (
    tester,
  ) async {
    await _montar(tester, api, tecnicoId: 't1');
    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    expect(find.text('Ver su perfil'), findsOneWidget);
    expect(find.text('Reportar'), findsNothing);
  });

  testWidgets('CA_047_02 tocar una conversación de la lista la abre', (
    tester,
  ) async {
    await _montar(
      tester,
      api,
      inicio: const Scaffold(
        body: SingleChildScrollView(child: ConversacionesReales()),
      ),
    );
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(find.text('abierta /conversaciones/c1'), findsOneWidget);
  });

  testWidgets('CA_047_17 en inglés el botón de volver también se '
      'traduce', (tester) async {
    await _montar(tester, api, idioma: const Locale('en'));
    // El encabezado de la maqueta: volver es un icono con su descripción.
    expect(find.byTooltip('Atrás'), findsNothing);
    expect(find.byTooltip('Back'), findsOneWidget);
  });

  final fallasDeEnvio = <String, (Failure, String)>{
    'content_rejected': (
      const ContenidoRechazadoFailure(),
      'No se permite este tipo de contenido (groserías u ofensas), por eso no se envió. Cámbialo e inténtalo de nuevo.',
    ),
    '429': (
      const DemasiadosIntentosFailure(espera: Duration(seconds: 12)),
      'Enviaste muchos mensajes. Espera 12 segundos.',
    ),
    '503': (
      const ServicioNoDisponibleFailure(),
      'No pudimos enviar el mensaje. Intenta de nuevo en un momento.',
    ),
  };
  for (final MapEntry(key: caso, value: (falla, texto))
      in fallasDeEnvio.entries) {
    testWidgets('CA_047_06 con $caso muestra su texto y conserva lo '
        'escrito', (tester) async {
      api.errorAlEnviar = falla;
      await _montar(tester, api);
      await tester.enterText(find.byType(TextField), 'Hola');
      await tester.pump();
      await tester.tap(find.byTooltip('Enviar'));
      await tester.pumpAndSettle();
      expect(find.text(texto), findsOneWidget);
      expect(find.text('Hola'), findsOneWidget);
      expect(api.enviados, ['Hola']);
    });
  }

  testWidgets('CA_047_15 el técnico no tiene menú', (tester) async {
    api.actual = detalleFalso(rol: 'tecnico', visitaId: 'v1');
    await _montar(tester, api, tecnicoId: 't1');
    expect(find.byTooltip('Más opciones'), findsNothing);
  });

  testWidgets('CA_047_17 cabe al 200 % en 320 × 640, con controles de 48 dp '
      'y cada mensaje leído junto', (tester) async {
    fijarPantalla(tester, escalaDeTexto: 2);
    final semantica = tester.ensureSemantics();
    api.actual = detalleFalso(visitaId: 'v1');
    await _montar(tester, api);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    expect(
      find.bySemanticsLabel(RegExp(r'Tú · .+\s+Mañana a las diez')),
      findsOneWidget,
    );
    semantica.dispose();
  });

  testWidgets('CA_047_17 en inglés los textos salen del ARB', (tester) async {
    api.primera = [];
    await _montar(tester, api, idioma: const Locale('en'));
    expect(find.text('Write the first message.'), findsOneWidget);
    expect(find.text('How long does it take?'), findsOneWidget);
  });

  testWidgets('CA_047_01 «Preguntar» abre la conversación del técnico y entra '
      'en ella', (tester) async {
    await _montar(
      tester,
      api,
      inicio: const Scaffold(
        body: BotonConversacion(
          etiqueta: 'Preguntar',
          solicitudId: 's1',
          tecnicoId: 't1',
          kind: Bk.ghost,
        ),
      ),
    );
    await tester.tap(find.text('Preguntar'));
    await tester.pumpAndSettle();
    expect(api.aperturas, [(solicitudId: 's1', tecnicoId: 't1')]);
    expect(find.text('abierta /conversaciones/c1?tecnico=t1'), findsOneWidget);
  });

  testWidgets('CA_047_01 si no se puede abrir, lo dice y no '
      'navega', (tester) async {
    api.errorAlAbrir = const ConflictoFailure();
    await _montar(
      tester,
      api,
      inicio: const Scaffold(
        body: BotonConversacion(etiqueta: 'Chatear', solicitudId: 's1'),
      ),
    );
    await tester.tap(find.text('Chatear'));
    await tester.pump();
    expect(find.text('La conversación está cerrada.'), findsOneWidget);
    expect(find.textContaining('abierta /'), findsNothing);
  });

  group('spec 052, bloquear desde el chat', () {
    final creado = jsonOk({'bloqueoId': 'b-1'}, estado: 201);

    Future<void> abrirBloquear(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bloquear'));
      await tester.pumpAndSettle();
    }

    Future<void> confirmar(WidgetTester tester) async {
      await tester.tap(find.text('Sí, bloquear'));
      await tester.pumpAndSettle();
    }

    testWidgets('CA_052_01 apagado, el menú es el de la 047 y no se llama '
        'a nada', (tester) async {
      api.actual = detalleFalso(rol: 'tecnico', visitaId: 'v1');
      await _montar(tester, api, tecnicoId: 't1');
      expect(find.byTooltip('Más opciones'), findsNothing);
    });

    for (final (rol, visita) in [
      ('cliente', null),
      ('cliente', 'v1'),
      ('tecnico', null),
      ('tecnico', 'v1'),
    ]) {
      final conVisita = visita == null ? 'sin' : 'con';
      testWidgets('CA_052_02 encendido, $rol $conVisita visita ve '
          '«Bloquear»', (tester) async {
        api.actual = detalleFalso(rol: rol, visitaId: visita);
        await _montar(tester, api, bloqueos: ApiFalsa((_) => creado));
        await tester.tap(find.byTooltip('Más opciones'));
        await tester.pumpAndSettle();
        expect(find.text('Bloquear'), findsOneWidget);
        expect(
          find.text('Reportar'),
          rol == 'cliente' && visita != null ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('CA_052_02 en una conversación cerrada también se puede '
        'bloquear', (tester) async {
      api.actual = detalleFalso(estado: 'cerrada', motivoCierre: 'dismissed');
      await _montar(tester, api, bloqueos: ApiFalsa((_) => creado));
      await tester.tap(find.byTooltip('Más opciones'));
      await tester.pumpAndSettle();
      expect(find.text('Bloquear'), findsOneWidget);
    });

    testWidgets('CA_052_03 la confirmación dice qué pasa y Cancelar no llama '
        'a nada', (tester) async {
      final red = ApiFalsa((_) => creado);
      await _montar(tester, api, bloqueos: red);
      await abrirBloquear(tester);
      expect(find.text('¿Bloquear a esta persona?'), findsOneWidget);
      expect(
        find.text(
          'No podrán escribirse. No se le avisa que la bloqueaste. '
          'Puedes deshacerlo.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(red.peticiones, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('CA_052_04 CA_052_12 una sola petición por conversación, '
        'también con visita, y el botón espera la respuesta', (tester) async {
      final respuesta = Completer<http.Response>();
      final red = ApiFalsa((_) => respuesta.future);
      api.actual = detalleFalso(visitaId: 'v1');
      await _montar(tester, api, bloqueos: red);
      await abrirBloquear(tester);
      await tester.tap(find.text('Sí, bloquear'));
      await tester.pump();

      expect(find.text('Bloqueando…'), findsOneWidget);
      final boton = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(boton.onPressed, isNull);
      await tester.tap(find.text('Bloqueando…'), warnIfMissed: false);
      await tester.pump();

      respuesta.complete(creado);
      await tester.pumpAndSettle();
      expect(red.llamadas, ['POST me/bloqueos/conversaciones/c1']);
      expect(red.peticiones.single.cuerpo, isEmpty);
    });

    testWidgets('CA_052_05 con 201 avisa, relee la conversación una vez y '
        '«Deshacer» dura 10 segundos', (tester) async {
      await _montar(tester, api, bloqueos: ApiFalsa((_) => creado));
      final lecturas = api.lecturasDeDetalle;
      await abrirBloquear(tester);
      await confirmar(tester);

      expect(find.text('Bloqueaste a esta persona.'), findsOneWidget);
      expect(find.text('Deshacer'), findsOneWidget);
      expect(api.lecturasDeDetalle, lecturas + 1);

      await tester.pump(const Duration(seconds: 9));
      expect(find.text('Deshacer'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Deshacer'), findsNothing);
    });

    testWidgets('CA_052_06 «Deshacer» manda un DELETE por bloqueoId', (
      tester,
    ) async {
      final red = ApiFalsa(
        (p) => p.metodo == 'POST' ? creado : http.Response('', 204),
      );
      await _montar(tester, api, bloqueos: red);
      await abrirBloquear(tester);
      await confirmar(tester);
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();

      expect(red.llamadas.last, 'DELETE me/bloqueos/b-1');
      expect(red.llamadas.where((l) => l.startsWith('DELETE')), hasLength(1));
      expect(
        find.text(
          'Desbloqueaste a esta persona. Puede tardar hasta un minuto en '
          'poder escribirse de nuevo.',
        ),
        findsOneWidget,
      );
    });

    for (final (estado, code, texto) in [
      (
        404,
        'conversation_not_found',
        'Esta conversación ya no está disponible.',
      ),
      (422, null, 'Esta conversación ya no está disponible.'),
      (409, 'already_blocked', 'Ya habías bloqueado a esta persona.'),
      (
        503,
        'messaging_unavailable',
        'No pudimos bloquear ahora; no se cambió nada. Intenta de nuevo en un '
            'momento.',
      ),
    ]) {
      testWidgets('CA_052_07 con $estado muestra su texto, sin «Deshacer» ni '
          'reintento', (tester) async {
        final red = ApiFalsa(
          (_) => code == null
              ? http.Response('', estado)
              : jsonOk({'code': code}, estado: estado),
        );
        await _montar(tester, api, bloqueos: red);
        await abrirBloquear(tester);
        await confirmar(tester);

        expect(find.text(texto), findsOneWidget);
        expect(find.text('Deshacer'), findsNothing);
        expect(red.peticiones, hasLength(1));
      });
    }

    testWidgets('CA_052_07 deshacer un bloqueo que ya no existe lo dice', (
      tester,
    ) async {
      final red = ApiFalsa(
        (p) => p.metodo == 'POST'
            ? creado
            : jsonOk({'code': 'block_not_found'}, estado: 404),
      );
      await _montar(tester, api, bloqueos: red);
      await abrirBloquear(tester);
      await confirmar(tester);
      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();

      expect(find.text('Esa persona ya no estaba bloqueada.'), findsOneWidget);
    });

    testWidgets('CA_052_11 en inglés los textos salen del ARB', (tester) async {
      await _montar(
        tester,
        api,
        idioma: const Locale('en'),
        bloqueos: ApiFalsa((_) => creado),
      );
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Block'));
      await tester.pumpAndSettle();
      expect(find.text('Block this person?'), findsOneWidget);
      await tester.tap(find.text('Yes, block'));
      await tester.pumpAndSettle();
      expect(find.text('You blocked this person.'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });
  });
}
