// Montaje común de un widget suelto de la maqueta con idioma, escala de texto
// y repositorios falsos, y el toque de un texto que puede estar fuera de vista.
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'preparar_maqueta.dart';

/// Monta [hijo] dentro de un `Scaffold` desplazable, con [overrides],
/// [idioma] y la escala de texto [escala].
Future<void> montarConEscala(
  WidgetTester tester, {
  required List<Override> overrides,
  required Locale idioma,
  required double escala,
  required Widget hijo,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: hijo)),
      ),
    ),
  );
  await asentarMaqueta(tester);
}

/// Lleva [texto] a la vista y lo toca.
Future<void> tocarVisible(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await asentarMaqueta(tester);
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}
