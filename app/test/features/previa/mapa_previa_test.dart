// Spec 027, decisión D-12 y enmienda del 2026-11-30: la previa es un mapa
// ilustrativo a pantalla completa con un panel plegable, sin expertos
// inventados.
import 'dart:io';

import 'package:app/core/router/rutas.dart';
import 'package:app/features/previa/domain/vista_mapa.dart';
import 'package:app/features/previa/presentation/mapa/mapa_previa.dart';
import 'package:app/features/previa/presentation/panel_expertos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_previa.dart';

const _vacio = 'Aún no hay técnicos en tu zona';

Future<PreviaMontada> _montar(
  WidgetTester tester, {
  Locale idioma = const Locale('es'),
  double escala = 1,
  Size? tamano,
}) => montarPrevia(
  tester,
  catalogo: CatalogoFalso.con([ele, mec, plo]),
  idioma: idioma,
  escalaDeTexto: escala,
  tamano: tamano,
);

VistaMapa _vista(WidgetTester tester) =>
    tester.widget<MapaPrevia>(find.byType(MapaPrevia)).controlador.vista.value!;

List<File> _fuentes(String ruta) =>
    Directory(ruta)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

void main() {
  testWidgets('CA_027_26 la previa trae el mapa, tu punto y el panel', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await _montar(tester);
    expect(find.byType(MapaPrevia), findsOneWidget);
    expect(find.bySemanticsLabel('Mapa ilustrativo.'), findsOneWidget);
    expect(find.bySemanticsLabel('Tú estás aquí'), findsOneWidget);
    expect(find.text(_vacio), findsOneWidget);
    expect(find.text('Ver lista'), findsOneWidget);
    expect(find.text('Explorar servicios y trabajos'), findsOneWidget);
    expect(find.byType(PanelExpertos), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('CA_027_E01 (sustituye CA_027_25 y CA_027_29) sin sesión no hay expertos de ejemplo ni rótulo: dice que aún '
      'no hay técnicos', (tester) async {
    await _montar(tester);
    expect(find.text(_vacio), findsOneWidget);
    expect(find.textContaining('Muestra'), findsNothing);
    expect(find.textContaining('Datos de ejemplo'), findsNothing);
    expect(find.textContaining('expertos cerca de ti'), findsNothing);
    expect(find.textContaining('Muy pronto'), findsNothing);
  });

  test('CA_027_E02 el código de la previa no trae expertos ni lugares', () {
    final prohibido = RegExp(
      r'expertosDeEjemplo|ExpertoDeEjemplo|Muestra |Tula|Tepeji|Malinche|'
      r'KNOCK_DEMO_DATOS|kReleaseMode',
    );
    for (final archivo in _fuentes('lib/features/previa')) {
      expect(
        archivo.readAsStringSync(),
        isNot(contains(prohibido)),
        reason: archivo.path,
      );
    }
  });

  testWidgets('CA_027_32 en inglés el panel sale del ARB inglés', (
    tester,
  ) async {
    await _montar(tester, idioma: const Locale('en'));
    expect(find.text('There are no pros in your area yet'), findsOneWidget);
    expect(find.text(_vacio), findsNothing);
    expect(find.text('See list'), findsOneWidget);
  });

  testWidgets('CA_027_35 elegir un oficio filtra el catálogo y no inventa '
      'expertos', (tester) async {
    await _montar(tester);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Mecánica'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mecánica'));
    await tester.pumpAndSettle();
    expect(find.text(_vacio), findsOneWidget);
    expect(find.textContaining('Muestra'), findsNothing);
  });

  group('zoom y desplazamiento', () {
    testWidgets('CA_027_27 acercar y alejar cambian la escala', (tester) async {
      await _montar(tester);
      final base = _vista(tester).k;
      await tester.tap(find.byTooltip('Acercar'));
      await tester.pump();
      final cerca = _vista(tester).k;
      expect(cerca, greaterThan(base));
      await tester.tap(find.byTooltip('Alejar'));
      await tester.pump();
      expect(_vista(tester).k, lessThan(cerca));
    });

    testWidgets(
      'CA_027_27 «Volver a mi ubicación» regresa a la vista inicial',
      (tester) async {
        await _montar(tester);
        final inicio = _vista(tester);
        await tester.tap(find.byTooltip('Acercar'));
        await tester.tap(find.byTooltip('Acercar'));
        await tester.pump();
        expect(_vista(tester).k, isNot(inicio.k));
        await tester.tap(find.byTooltip('Volver a mi ubicación'));
        await tester.pump();
        expect(_vista(tester).k, closeTo(inicio.k, 0.0001));
        expect(_vista(tester).x, closeTo(inicio.x, 0.01));
        expect(_vista(tester).y, closeTo(inicio.y, 0.01));
      },
    );

    testWidgets('CA_027_27 arrastrar el mapa lo mueve', (tester) async {
      await _montar(tester);
      final antes = _vista(tester);
      await tester.dragFrom(const Offset(200, 330), const Offset(-60, 0));
      await tester.pump();
      expect(_vista(tester).x, lessThan(antes.x - 30));
      expect(_vista(tester).y, closeTo(antes.y, 1));
    });
  });

  testWidgets('CA_027_28 «Ver lista» no pide cuenta', (tester) async {
    final previa = await _montar(tester);
    await tester.tap(find.text('Ver lista'));
    await tester.pumpAndSettle();
    expect(previa.ubicacion, Rutas.previa);
  });

  group('panel plegable', () {
    double cima(WidgetTester tester) =>
        tester.getTopLeft(find.byType(PanelExpertos)).dy +
        tester
            .getTopLeft(
              find
                  .descendant(
                    of: find.byType(PanelExpertos),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .dy;

    testWidgets('CA_027_36 «Ver lista» sube el panel y «Ver mapa» lo baja', (
      tester,
    ) async {
      await _montar(tester);
      final mitad = cima(tester);
      await tester.tap(find.text('Ver lista'));
      await tester.pumpAndSettle();
      expect(find.text('Ver mapa'), findsOneWidget);
      expect(find.text('Ver lista'), findsNothing);
      expect(cima(tester), lessThan(mitad));

      await tester.tap(find.text('Ver mapa'));
      await tester.pumpAndSettle();
      expect(find.text('Ver lista'), findsOneWidget);
      expect(cima(tester), closeTo(mitad, 1));
    });

    testWidgets('CA_027_36 arrastrar el panel hacia abajo lo deja asomado', (
      tester,
    ) async {
      await _montar(tester);
      final mitad = cima(tester);
      await tester.drag(find.text(_vacio), const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(cima(tester), greaterThan(mitad + 100));
      expect(find.text(_vacio), findsOneWidget);
    });
  });

  group('accesibilidad', () {
    testWidgets('CA_027_06 los botones del mapa miden al menos 48 dp', (
      tester,
    ) async {
      await _montar(tester);
      for (final etiqueta in ['Acercar', 'Alejar', 'Volver a mi ubicación']) {
        final t = tester.getSize(find.byTooltip(etiqueta));
        expect(t.width, greaterThanOrEqualTo(48), reason: etiqueta);
        expect(t.height, greaterThanOrEqualTo(48), reason: etiqueta);
      }
    });

    testWidgets('CA_027_31 el mapa y el panel al 200 % no se desbordan', (
      tester,
    ) async {
      await _montar(tester, escala: 2, tamano: const Size(320, 640));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Ver lista'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
