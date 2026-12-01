// Specs 017 y 045: «Mis datos» guarda en el servidor (`PUT /me`) antes de decir
// que se guardó. Solo datos ficticios.
import 'dart:async';

import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/pantallas_cuenta.dart' show editarDatos;
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

Map<String, Object?> _zonaJson({bool enCobertura = true}) => {
  'enCobertura': enCobertura,
  'ciudadPiloto': 'Ciudad Prueba',
  'colonias': [
    if (enCobertura)
      for (final (id, nombre) in const [
        ('c-1', 'Col. Uno'),
        ('c-2', 'Col. Dos'),
      ])
        {'id': id, 'nombre': nombre, 'cp': '00001', 'municipio': 'Prueba'},
  ],
};

/// API con el perfil «Ana López», Col. Uno. [guardar] responde al `PUT /me`.
ApiFalsa _api({
  FutureOr<http.Response> Function(PeticionApi)? guardar,
  FutureOr<http.Response> Function()? perfil,
  FutureOr<http.Response> Function()? zona,
}) => ApiFalsa((p) {
  if (p.ruta == 'me' && p.metodo == 'PUT') {
    return guardar?.call(p) ??
        jsonOk(
          perfilJson(
            nombre: p.json['nombre'] as String?,
            colonia: p.json['colonia'] as String?,
            codigoPostal: p.json['codigoPostal'] as String?,
          ),
        );
  }
  if (p.ruta == 'me') {
    return perfil?.call() ??
        jsonOk(perfilJson(colonia: 'Col. Uno', codigoPostal: '00001'));
  }
  if (p.ruta.startsWith('zonas/cp/')) {
    return zona?.call() ?? jsonOk(_zonaJson());
  }
  if (p.ruta == 'me/direcciones') return jsonOk(<Object?>[]);
  return http.Response('', 404);
});

Iterable<PeticionApi> _guardados(ApiFalsa api) =>
    api.peticiones.where((p) => p.metodo == 'PUT' && p.ruta == 'me');

/// Abre la hoja «Mis datos» con sesión y API (o sin ellas con [conSesion]).
Future<List<String>> _abrir(
  WidgetTester tester,
  ApiFalsa api, {
  bool conSesion = true,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  SharedPreferences.setMockInitialValues({});
  maq.user
    ..name = 'Ana López'
    ..col = 'Col. Uno'
    ..cp = '00001';
  final avisos = <String>[];
  final sub = maq.avisos.stream.listen((a) => avisos.add(a.msg));
  addTearDown(sub.cancel);
  final c = contenedorConApi(api, tokens: conSesion ? tokensA : null);
  addTearDown(c.dispose);
  // La pestaña «Mi cuenta» mantiene vivo el perfil detrás de la hoja.
  c.listen(perfilControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => BtnK('Abrir', () => editarDatos(context)),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await asentarMaqueta(tester);
  return avisos;
}

Future<void> _tocar(WidgetTester tester, Finder que) async {
  await tester.ensureVisible(que);
  await asentarMaqueta(tester);
  await tester.tap(que);
  await asentarMaqueta(tester);
}

Finder get _nombre => find.byType(TextField).first;
Finder get _codigoPostal => find.widgetWithText(TextField, '00001');

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_017_07 «Guardar cambios» manda PUT /me con el nombre nuevo '
      'y conserva colonia y código postal', (tester) async {
    final api = _api();
    final avisos = await _abrir(tester, api);

    await tester.enterText(_nombre, 'Beto Ruiz');
    await tester.pump();
    await _tocar(tester, find.text('Guardar cambios'));

    expect(_guardados(api).single.json, {
      'nombre': 'Beto Ruiz',
      'colonia': 'Col. Uno',
      'codigoPostal': '00001',
    });
    expect(avisos, ['Datos actualizados']);
    expect(maq.user.name, 'Beto Ruiz');
    expect(find.text('Guardar cambios'), findsNothing);
  });

  testWidgets('CA_017_07 la colonia elegida del servidor viaja con su código '
      'postal', (tester) async {
    final api = _api();
    await _abrir(tester, api);

    await _tocar(tester, find.widgetWithText(ChipK, 'Col. Dos'));
    await _tocar(tester, find.text('Guardar cambios'));

    expect(_guardados(api).single.json['colonia'], 'Col. Dos');
    expect(_guardados(api).single.json['codigoPostal'], '00001');
    expect(maq.user.col, 'Col. Dos');
  });

  testWidgets('CA_045_02 con servidor no se ofrecen las colonias de ejemplo', (
    tester,
  ) async {
    await _abrir(tester, _api());
    expect(find.widgetWithText(ChipK, 'Col. La Malinche'), findsNothing);
    expect(find.widgetWithText(ChipK, 'Col. Uno'), findsOneWidget);
  });

  testWidgets('CA_017_10 sin conexión al guardar: no dice que guardó, conserva '
      'lo escrito y permite volver a intentar', (tester) async {
    var sinRed = true;
    final api = _api(
      guardar: (p) {
        if (sinRed) throw http.ClientException('sin red');
        return jsonOk(perfilJson(nombre: 'Beto Ruiz'));
      },
    );
    final avisos = await _abrir(tester, api);

    await tester.enterText(_nombre, 'Beto Ruiz');
    await tester.pump();
    await _tocar(tester, find.text('Guardar cambios'));

    expect(avisos, isEmpty);
    expect(maq.user.name, 'Ana López');
    expect(find.textContaining('No pudimos conectar'), findsOneWidget);
    expect(find.text('Beto Ruiz'), findsOneWidget);
    expect(_guardados(api), hasLength(1), reason: 'sin reintento solo');

    sinRed = false;
    await _tocar(tester, find.text('Guardar cambios'));
    expect(avisos, ['Datos actualizados']);
    expect(maq.user.name, 'Beto Ruiz');
  });

  testWidgets('CA_017_E01 un 422 se muestra y la colonia del teléfono no '
      'cambia', (tester) async {
    final api = _api(guardar: (_) => http.Response('', 422));
    final avisos = await _abrir(tester, api);

    await _tocar(tester, find.widgetWithText(ChipK, 'Col. Dos'));
    await _tocar(tester, find.text('Guardar cambios'));

    expect(avisos, isEmpty);
    expect(maq.user.col, 'Col. Uno');
    expect(find.textContaining('Revisa los datos'), findsOneWidget);
  });

  testWidgets('CA_017_10 mientras guarda no se puede mandar dos veces', (
    tester,
  ) async {
    final respuesta = Completer<http.Response>();
    final api = _api(guardar: (_) => respuesta.future);
    final avisos = await _abrir(tester, api);

    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pump();
    expect(find.text('Guardando…'), findsOneWidget);
    await tester.tap(find.text('Guardando…'), warnIfMissed: false);
    await tester.pump();
    expect(_guardados(api), hasLength(1));
    expect(avisos, isEmpty);

    respuesta.complete(jsonOk(perfilJson()));
    await asentarMaqueta(tester);
    expect(avisos, ['Datos actualizados']);
  });

  testWidgets('CA_045_12 si el perfil no carga hay error y Reintentar, sin '
      'botón de guardar', (tester) async {
    var falla = true;
    final api = _api(
      perfil: () => falla
          ? http.Response('', 503)
          : jsonOk(perfilJson(colonia: 'Col. Uno', codigoPostal: '00001')),
    );
    await _abrir(tester, api);

    expect(find.text('Guardar cambios'), findsNothing);
    falla = false;
    await _tocar(tester, find.text('Reintentar'));
    expect(find.text('Guardar cambios'), findsOneWidget);
  });

  testWidgets('CA_017_08 un código postal incompleto no llama a la API', (
    tester,
  ) async {
    final api = _api();
    await _abrir(tester, api);
    final antes = api.peticiones.length;

    await tester.enterText(_codigoPostal, '123');
    await _tocar(tester, find.text('Buscar'));

    expect(find.textContaining('Escribe los 5 números'), findsOneWidget);
    expect(api.peticiones, hasLength(antes));
  });

  testWidgets('CA_017_04 un código sin colonias se dice sin nombrar una '
      'ciudad', (tester) async {
    await _abrir(
      tester,
      _api(zona: () => jsonOk(_zonaJson(enCobertura: false))),
    );
    expect(
      find.text('Aún no tenemos ese código postal. Revisa los 5 números.'),
      findsOneWidget,
    );
  });

  testWidgets('CA_017_10 si las colonias no cargan se puede reintentar con '
      'Buscar y el nombre se guarda igual', (tester) async {
    var falla = true;
    final api = _api(
      zona: () => falla ? http.Response('', 503) : jsonOk(_zonaJson()),
    );
    final avisos = await _abrir(tester, api);
    expect(find.byType(ChipK), findsNothing);
    expect(find.textContaining('No pudimos conectar'), findsOneWidget);

    falla = false;
    await _tocar(tester, find.text('Buscar'));
    expect(find.widgetWithText(ChipK, 'Col. Dos'), findsOneWidget);

    await _tocar(tester, find.text('Guardar cambios'));
    expect(avisos, ['Datos actualizados']);
  });

  testWidgets('CA_045_01 sin sesión la hoja sigue siendo de ejemplo y no '
      'llama a la API', (tester) async {
    final api = _api();
    final avisos = await _abrir(tester, api, conSesion: false);

    await tester.enterText(_nombre, 'Beto Ruiz');
    await tester.pump();
    await _tocar(tester, find.text('Guardar cambios'));

    expect(_guardados(api), isEmpty);
    expect(avisos, ['Datos actualizados']);
    expect(maq.user.name, 'Beto Ruiz');
  });
}
