// Monta «Avisos» con un aviso de un tipo dado y la API falsa (spec 034). Solo
// datos ficticios.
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

import 'api_falsa.dart';
import 'montar_app.dart';
import 'preparar_maqueta.dart';

Map<String, Object?> avisoDeBandeja(
  String tipo, {
  bool leido = false,
  Map<String, Object?>? extra,
}) => {
  'id': 'a1',
  'tipo': tipo,
  'comoRol': 'tecnico',
  'titulo': 'Aviso de prueba',
  'texto': 'Texto que manda el servidor',
  'leido': leido,
  'creadoEn': '2026-12-01T18:00:00Z',
  ...?extra,
};

/// [rutas] son los destinos a los que puede llevar tocar el aviso.
Future<ApiFalsa> montarBandeja(
  WidgetTester tester,
  String tipo, {
  Map<String, Object?>? extra,
  List<GoRoute> rutas = const [],
}) async {
  final api = ApiFalsa(
    (p) => p.metodo == 'POST'
        ? http.Response('', 204)
        : jsonOk({
            'items': [avisoDeBandeja(tipo, extra: extra)],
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
      ...rutas,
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
