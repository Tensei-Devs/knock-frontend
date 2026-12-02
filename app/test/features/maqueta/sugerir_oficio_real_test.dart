// Spec 051: el botón «Sugerir oficio con mi foto» montado solo, para idioma,
// accesibilidad y el envío único. Solo datos ficticios.
import 'dart:async';

import 'package:app/features/actividad/actividad.dart';
import 'package:app/features/actividad/data/sugerencia_oficio_api.dart';
import 'package:app/features/maqueta/sugerir_oficio_real.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/accesibilidad.dart';
import '../../soporte/api_falsa.dart';
import '../../soporte/preparar_maqueta.dart';

final _azure = jsonOk({
  'estado': 'sugerido',
  'fuente': 'azure_vision',
  'sugerencias': [
    {'oficioClave': 'plo', 'nombre': 'Plomería'},
  ],
});

Future<List<String>> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  Locale idioma = const Locale('es'),
  double escala = 1,
}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final subidas = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sugerenciaOficioRepositoryProvider.overrideWithValue(
          SugerenciaOficioApi(transporte: api.cliente, url: urlApiPrueba),
        ),
      ],
      child: MaterialApp(
        locale: idioma,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SugerirOficioReal(
                fotoPrincipal: '/privado/foto1.jpg',
                descripcion: 'Gotea la llave del baño',
                subir: (ruta) async {
                  subidas.add(ruta);
                  return 'a' * 32;
                },
                oficioElegido: null,
                alElegir: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await asentarMaqueta(tester);
  return subidas;
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_051_04 el botón espera la respuesta y sale una sola '
      'llamada', (tester) async {
    final respuesta = Completer<http.Response>();
    final api = ApiFalsa((_) => respuesta.future);
    final subidas = await _montar(tester, api);

    await tester.tap(find.text('Sugerir oficio con mi foto'));
    await asentarMaqueta(tester);
    await tester.tap(find.text('Enviar la foto'));
    // Deja cerrar el aviso; la respuesta sigue pendiente.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(
      find.text('Sugerir oficio con mi foto'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);

    respuesta.complete(_azure);
    await asentarMaqueta(tester);
    expect(api.peticiones, hasLength(1));
    expect(subidas, ['/privado/foto1.jpg']);
    expect(find.text('Plomería'), findsOneWidget);
    // IA-R1: la sugerencia de oficio se puede reportar.
    expect(find.text('Reportar respuesta'), findsOneWidget);
  });

  testWidgets('CA_051_12 en inglés los textos salen del ARB', (tester) async {
    final api = ApiFalsa((_) => _azure);
    await _montar(tester, api, idioma: const Locale('en'));

    await tester.tap(find.text('Suggest a trade from my photo'));
    await asentarMaqueta(tester);
    expect(find.text('Use your photo to suggest the trade?'), findsOneWidget);
    await tester.tap(find.text('Send the photo'));
    await asentarMaqueta(tester);
    expect(
      find.text(
        'Automatic suggestion from your photo, made with Microsoft artificial '
        'intelligence. It can be wrong; you choose.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('CA_051_12 al 200 % en 320 × 640, con 48 dp y el rótulo junto '
      'a las sugerencias', (tester) async {
    final semantica = tester.ensureSemantics();
    final api = ApiFalsa((_) => _azure);
    await _montar(tester, api, escala: 2);

    await tester.tap(find.text('Sugerir oficio con mi foto'));
    await asentarMaqueta(tester);
    await tester.tap(find.text('Enviar la foto'));
    await asentarMaqueta(tester);

    await expectAccesible(tester);
    expect(tester.takeException(), isNull);
    final nodo = tester.getSemantics(find.text('Plomería'));
    expect(nodo, isNotNull);
    semantica.dispose();
  });
}
