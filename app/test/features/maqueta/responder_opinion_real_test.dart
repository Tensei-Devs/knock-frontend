// Spec 041: «Mi reputación (Responder)» (OPI-03). Solo datos ficticios.
import 'dart:async';

import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/pantallas_tecnico2.dart'
    show ReputacionScreen;
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/accesibilidad.dart';
import '../../soporte/api_falsa.dart';
import '../../soporte/mi_perfil_json.dart';
import '../../soporte/opiniones_falsas.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _idTecnico = 't-1';

Map<String, Object?> _sinRespuesta(String id) => {
  ...opinionJson(id),
  'respuesta': null,
};

ApiFalsa _api({
  FutureOr<http.Response> Function()? opiniones,
  FutureOr<http.Response> Function(PeticionApi)? responder,
}) => ApiFalsa((p) {
  if (p.ruta == 'tecnicos/me/reputacion') {
    return jsonOk({
      'promedio': 4.5,
      'total': 1,
      'distribucion': {'5': 1},
      'nivel': 'confiable',
    });
  }
  if (p.ruta == 'tecnicos/me') {
    return jsonOk({...miPerfilJson(), 'id': _idTecnico});
  }
  if (p.ruta == 'tecnicos/$_idTecnico/opiniones') {
    return opiniones?.call() ?? jsonOk(paginaJson([_sinRespuesta('o-1')]));
  }
  if (p.metodo == 'POST' && p.ruta == 'opiniones/o-1/respuesta') {
    return responder?.call(p) ?? http.Response('', 200);
  }
  return http.Response('', 404);
});

Iterable<PeticionApi> _enviadas(ApiFalsa api) =>
    api.peticiones.where((p) => p.metodo == 'POST');

Future<List<String>> _abrir(
  WidgetTester tester,
  ApiFalsa api, {
  Locale idioma = const Locale('es'),
  double escalaDeTexto = 1,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil, escalaDeTexto: escalaDeTexto);
  final avisos = <String>[];
  final sub = maq.avisos.stream.listen((a) => avisos.add(a.msg));
  addTearDown(sub.cancel);
  final c = contenedorConApi(api);
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ReputacionScreen(),
      ),
    ),
  );
  await asentarMaqueta(tester);
  return avisos;
}

Future<void> _tocar(WidgetTester tester, Finder que) async {
  await tester.ensureVisible(que);
  await asentarMaqueta(tester);
  await tester.tap(que);
  await asentarMaqueta(tester);
}

Future<void> _escribirYPublicar(WidgetTester tester, String texto) async {
  await _tocar(tester, find.text('Responder'));
  await tester.enterText(find.byType(TextField), texto);
  await tester.pump();
  await _tocar(tester, find.text('Publicar respuesta'));
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_041_09 el técnico responde una opinión y la ve respondida', (
    tester,
  ) async {
    var respondida = false;
    final api = _api(
      opiniones: () => jsonOk(
        paginaJson([
          if (respondida) opinionJson('o-1') else _sinRespuesta('o-1'),
        ]),
      ),
      responder: (_) {
        respondida = true;
        return http.Response('', 200);
      },
    );
    final avisos = await _abrir(tester, api);

    await _escribirYPublicar(tester, '  Gracias  ');

    expect(_enviadas(api).single.json, {'texto': 'Gracias'});
    expect(avisos, ['Publicamos tu respuesta.']);
    expect(find.text('Publicar respuesta'), findsNothing);
    expect(find.text('Respuesta del técnico: Gracias'), findsOneWidget);
    expect(find.text('Responder'), findsNothing);
  });

  testWidgets('CA_041_09 una opinión con respuesta no ofrece «Responder»', (
    tester,
  ) async {
    await _abrir(
      tester,
      _api(opiniones: () => jsonOk(paginaJson([opinionJson('o-1')]))),
    );
    expect(find.text('Respuesta del técnico: Gracias'), findsOneWidget);
    expect(find.text('Responder'), findsNothing);
  });

  for (final (nombre, estado, cuerpo, mensaje) in [
    ('403', 403, '', 'No tienes permiso para hacer esto.'),
    (
      '409',
      409,
      '{"code":"review_already_answered"}',
      'Esta opinión ya tiene respuesta.',
    ),
  ]) {
    testWidgets('CA_041_11 un $nombre muestra el mensaje y conserva lo '
        'escrito', (tester) async {
      final api = _api(
        responder: (_) => http.Response(
          cuerpo,
          estado,
          headers: {'content-type': 'application/problem+json'},
        ),
      );
      final avisos = await _abrir(tester, api);

      await _escribirYPublicar(tester, 'Mi respuesta');

      expect(find.text(mensaje), findsOneWidget);
      expect(find.text('Mi respuesta'), findsOneWidget);
      expect(avisos, isEmpty);
      expect(_enviadas(api), hasLength(1), reason: 'sin reintento solo');
    });
  }

  testWidgets('CA_041_09 sin texto no se puede publicar', (tester) async {
    final api = _api();
    await _abrir(tester, api);
    await _tocar(tester, find.text('Responder'));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await _tocar(tester, find.text('Publicar respuesta'));
    expect(_enviadas(api), isEmpty);
    expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 500);
  });

  testWidgets('CA_041_15 carga, vacío y error con Reintentar', (tester) async {
    final primera = Completer<http.Response>();
    var vuelta = 0;
    final api = _api(
      opiniones: () => switch (vuelta++) {
        0 => primera.future,
        _ => jsonOk(paginaJson([])),
      },
    );
    fijarPantalla(tester, tamano: tamanoMovil);
    await _abrir(tester, api);
    expect(find.text('Cargando las opiniones…'), findsOneWidget);

    primera.complete(http.Response('', 503));
    await asentarMaqueta(tester);
    expect(find.textContaining('No pudimos conectar'), findsOneWidget);

    await _tocar(tester, find.text('Reintentar'));
    expect(find.textContaining('Aún sin opiniones'), findsOneWidget);
    expect(find.text('Responder'), findsNothing);
  });

  testWidgets('CA_041_16 en inglés los textos salen del ARB', (tester) async {
    await _abrir(tester, _api(), idioma: const Locale('en'));
    await _tocar(tester, find.text('Reply'));
    expect(find.text('Publish reply'), findsOneWidget);
    expect(find.text('Your reply'), findsOneWidget);
  });

  testWidgets('CA_041_17 responder es accesible y admite texto al 200 %', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await _abrir(tester, _api(), escalaDeTexto: 2);
    await tester.ensureVisible(find.text('Responder'));
    await asentarMaqueta(tester);
    await expectAccesible(tester);
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });
}
