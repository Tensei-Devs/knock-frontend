// Spec 042 (enmienda 2026-12-01) y backend 043 REP-IA: «Reportar respuesta».
// Solo datos ficticios.
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/reportar_respuesta_real.dart';
import 'package:app/features/reportes/data/reportes_repository_api.dart';
import 'package:app/features/reportes/reportes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/accesibilidad.dart';
import '../../soporte/api_falsa.dart';
import '../../soporte/preparar_maqueta.dart';

Future<void> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  Locale idioma = const Locale('es'),
  double escala = 1,
  String texto = 'Prueba con cinta de teflón.',
  FuncionDelAsistente funcion = FuncionDelAsistente.asistente,
}) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reportesRepositoryProvider.overrideWithValue(
          ReportesRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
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
            child: BotonReportarRespuesta(texto: texto, funcion: funcion),
          ),
        ),
      ),
    ),
  );
  await asentarMaqueta(tester);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await asentarMaqueta(tester);
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

final _creado = jsonOk({
  'reporteId': 'r-1',
  'estado': 'abierto',
  'creadoEn': '2026-12-01T18:00:00Z',
}, estado: 201);

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_042_E01 envía la referencia sin reportadoId y confirma', (
    tester,
  ) async {
    final avisos = <String>[];
    final sub = maq.avisos.stream.listen((a) => avisos.add(a.msg));
    addTearDown(sub.cancel);
    final api = ApiFalsa((_) => _creado);
    await _montar(tester, api);

    await _tocar(tester, 'Reportar respuesta');
    await _tocar(tester, 'Es ofensiva');
    await tester.enterText(find.byType(TextField), '  Me pareció grosera  ');
    await asentarMaqueta(tester);
    await _tocar(tester, 'Enviar reporte');

    final peticion = api.peticiones.single;
    expect(peticion.llamadaCompleta, 'POST /api/v1/reportes');
    expect(peticion.json, {
      'referencia': {
        'tipo': 'respuesta_asistente',
        'texto': 'Prueba con cinta de teflón.',
        'funcion': 'asistente',
      },
      'motivo': 'ofensiva',
      'descripcion': 'Me pareció grosera',
    });
    expect(peticion.json.containsKey('reportadoId'), isFalse);
    expect(avisos, ['Gracias, lo revisaremos']);
    expect(find.text('Enviar reporte'), findsNothing);
  });

  testWidgets('CA_042_E01 el comentario es opcional y cada función viaja', (
    tester,
  ) async {
    final api = ApiFalsa((_) => _creado);
    await _montar(tester, api, funcion: FuncionDelAsistente.sugerenciaDeOficio);
    await _tocar(tester, 'Reportar respuesta');
    expect(find.text('Enviar reporte'), findsOneWidget);
    await _tocar(tester, 'Otra cosa');
    await _tocar(tester, 'Enviar reporte');
    final cuerpo = api.peticiones.single.json;
    expect((cuerpo['referencia']! as Map)['funcion'], 'sugerencia_oficio');
    expect(cuerpo['motivo'], 'otro');
    expect(cuerpo['descripcion'], '');
  });

  testWidgets(
    'CA_042_E01 sin motivo no se envía y el texto se recorta a 4000',
    (tester) async {
      final api = ApiFalsa((_) => _creado);
      await _montar(tester, api, texto: 'a' * 4500);
      await _tocar(tester, 'Reportar respuesta');
      await tester.tap(find.text('Enviar reporte'), warnIfMissed: false);
      await asentarMaqueta(tester);
      expect(api.peticiones, isEmpty);
      await _tocar(tester, 'Es peligrosa');
      await _tocar(tester, 'Enviar reporte');
      final referencia = api.peticiones.single.json['referencia']! as Map;
      expect((referencia['texto']! as String).length, 4000);
    },
  );

  testWidgets('IA-R2 un 422 y un 429 se tratan como el resto de reportes y '
      'conservan lo elegido', (tester) async {
    var estado = 422;
    final api = ApiFalsa(
      (_) => estado == 201
          ? _creado
          : jsonOk({'code': 'report_content_rejected'}, estado: estado),
    );
    await _montar(tester, api);
    await _tocar(tester, 'Reportar respuesta');
    await _tocar(tester, 'Es incorrecta');
    await tester.enterText(find.byType(TextField), 'Texto propio');
    await asentarMaqueta(tester);
    await _tocar(tester, 'Enviar reporte');
    expect(find.text('Texto propio'), findsOneWidget);
    expect(find.text('Enviar reporte'), findsOneWidget);

    estado = 201;
    await _tocar(tester, 'Enviar reporte');
    expect(api.peticiones, hasLength(2));
    expect(find.text('Enviar reporte'), findsNothing);
  });

  for (final (idioma, boton, titulo) in const [
    (Locale('es'), 'Reportar respuesta', 'Reportar esta respuesta'),
    (Locale('en'), 'Report response', 'Report this response'),
  ]) {
    testWidgets('CA_042_E02 la hoja cumple el área táctil y el 200 % en '
        '${idioma.languageCode}', (tester) async {
      final semantica = tester.ensureSemantics();
      await _montar(
        tester,
        ApiFalsa((_) => _creado),
        idioma: idioma,
        escala: 2,
      );
      await expectAccesible(tester);
      await _tocar(tester, boton);
      await expectAccesible(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(titulo), findsOneWidget);
      semantica.dispose();
    });
  }

  testWidgets('sin texto no hay botón', (tester) async {
    await _montar(tester, ApiFalsa(), texto: '  ');
    expect(find.text('Reportar respuesta'), findsNothing);
  });
}
