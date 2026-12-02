// KNOCK-288 (spec 034, AVI-A1, AVI-A2 y CA-E01 y CA-E02): el aviso
// `opinion_nueva` sale con el icono de opiniones y abre la reputación del
// técnico; un tipo desconocido no tiene destino. Solo datos ficticios.
import 'package:app/features/bandeja_avisos/bandeja_avisos.dart';
import 'package:app/features/bandeja_avisos/data/bandeja_avisos_repository_api.dart';
import 'package:app/features/maqueta/avisos_reales.dart';
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/preparar_maqueta.dart';

Map<String, Object?> _aviso(String tipo, {bool leido = false}) => {
  'id': 'a1',
  'tipo': tipo,
  'comoRol': 'tecnico',
  'titulo': 'Aviso de prueba',
  'texto': 'Texto que manda el servidor',
  'leido': leido,
  'creadoEn': '2026-12-01T18:00:00Z',
};

Future<ApiFalsa> _montar(WidgetTester tester, String tipo) async {
  final api = ApiFalsa(
    (p) => p.metodo == 'POST'
        ? http.Response('', 204)
        : jsonOk({
            'items': [_aviso(tipo)],
            'siguienteCursor': null,
          }),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const Scaffold(body: SingleChildScrollView(child: AvisosReales())),
      ),
      GoRoute(
        path: RT.reputacion,
        builder: (_, _) => const Scaffold(body: Text('REPUTACION')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        conSesion(),
        bandejaAvisosRepositoryProvider.overrideWithValue(
          BandejaAvisosRepositoryApi(
            transporte: api.cliente,
            url: urlApiPrueba,
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await asentarMaqueta(tester);
  return api;
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_034_E01 opinion_nueva sale con el icono de opiniones y al '
      'tocarlo queda leído y abre la reputación', (tester) async {
    final api = await _montar(tester, 'opinion_nueva');
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsOneWidget);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('REPUTACION'), findsOneWidget);
  });

  testWidgets('CA_034_E02 un tipo desconocido se muestra con su texto y sin '
      'destino', (tester) async {
    final api = await _montar(tester, 'un_tipo_nuevo');
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNothing);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('REPUTACION'), findsNothing);
  });
}
