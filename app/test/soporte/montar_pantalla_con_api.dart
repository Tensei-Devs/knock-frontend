// Monta una pantalla de la maqueta con la API falsa y la sesión real, dentro de
// un router con las rutas a las que puede ir. Solo datos ficticios.
import 'dart:io';

import 'package:app/core/preferencias/directorio_fotos_borrador.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'api_falsa.dart';
import 'preparar_maqueta.dart';

/// Monta [pantalla] en `/prueba`; [rutas] son los destinos que puede abrir.
Future<ProviderContainer> montarPantallaConApi(
  WidgetTester tester,
  ApiFalsa api,
  Widget pantalla, {
  List<Override> extra = const [],
  List<RouteBase> rutas = const [],
  AlmacenSeguroEnMemoria? almacen,
  String idioma = 'es',
}) async {
  final fotos = Directory.systemTemp.createTempSync('knock_borrador');
  addTearDown(() => fotos.deleteSync(recursive: true));
  final c = contenedorConApi(
    api,
    almacen: almacen,
    extra: [
      ...extra,
      directorioFotosBorradorProvider.overrideWithValue(() async => fotos),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: '/prueba',
    routes: [
      GoRoute(
        path: '/prueba',
        builder: (_, _) => Scaffold(body: pantalla),
      ),
      ...rutas,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        locale: Locale(idioma),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await asentarMaqueta(tester);
  return c;
}

/// Toca el texto [texto] (lo deja a la vista antes) y espera a que se asiente.
Future<void> tocarElTexto(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

/// Escribe [texto] en el campo número [campo] de la pantalla.
Future<void> escribirEnCampo(
  WidgetTester tester,
  int campo,
  String texto,
) async {
  await tester.ensureVisible(find.byType(TextField).at(campo));
  await tester.enterText(find.byType(TextField).at(campo), texto);
  await asentarMaqueta(tester);
}
