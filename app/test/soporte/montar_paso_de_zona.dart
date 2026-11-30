import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/domain/ubicacion_repository.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/inicio/presentation/zona/paso_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/inicio/presentation/mapa/fakes_ubicacion.dart';
import 'zona_falsa.dart';

/// El selector de zona montado solo, con todo falso.
class PasoMontado {
  final zonas = ZonasFalsas();
  final listaEspera = ListaEsperaFalsa();
  final colonias = ColoniasFalsas();
  final ubicacion = UbicacionFalsa(
    const Concedida(latitud: 20.05, longitud: -99.34),
  );
  final confirmadas = <Colonia>[];
  int omitidas = 0;

  Future<void> montar(WidgetTester tester, {double escala = 1}) async {
    final c = ProviderContainer(
      overrides: [
        zonasRepositoryProvider.overrideWithValue(zonas),
        listaEsperaRepositoryProvider.overrideWithValue(listaEspera),
        coloniasRepositoryProvider.overrideWithValue(colonias),
        ubicacionRepositoryProvider.overrideWithValue(ubicacion),
      ],
    );
    addTearDown(c.dispose);
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: PasoDeZona(
                alConfirmar: confirmadas.add,
                alOmitir: () => omitidas++,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> buscar(WidgetTester tester, String cp) => buscarCp(tester, cp);
}

/// Escribe el código postal en el selector y toca «Buscar».
Future<void> buscarCp(WidgetTester tester, String cp) async {
  final campo = find.widgetWithText(TextField, 'Código postal');
  await tester.ensureVisible(campo);
  await tester.pumpAndSettle();
  await tester.enterText(campo, cp);
  await tocar(tester, 'Buscar');
}

Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}
