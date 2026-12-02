import 'package:app/core/errores/failure.dart';
import 'package:app/features/maqueta/agenda_real.dart';
import 'package:app/features/visita/domain/agenda.dart';
import 'package:app/features/visita/visita_providers.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/fecha_esperada.dart';

class _Agenda implements AgendaRepository {
  Failure? error;
  bool falla = false;
  bool vacia = false;
  bool paginar = false;
  String? cursorPedido;

  @override
  Future<PaginaAgenda> listar({String? cursor}) async {
    cursorPedido = cursor;
    if (error != null) throw error!;
    if (falla) throw const ServicioNoDisponibleFailure();
    if (vacia) return PaginaAgenda([], null);
    return PaginaAgenda([
      VisitaAgenda(
        id: cursor == null ? 'v1' : 'v2',
        estado: 'confirmada',
        modalidad: 'domicilio',
        fechaHora: DateTime.utc(2026, 11, 27, 12),
        dia: '2026-11-27',
        hora: cursor == null ? '12:00' : '13:00',
        precio: 100,
      ),
    ], paginar && cursor == null ? 'c2' : null);
  }
}

Future<void> _montar(
  WidgetTester tester,
  _Agenda repo, {
  String idioma = 'es',
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [agendaRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      locale: Locale(idioma),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: SingleChildScrollView(child: AgendaReal())),
    ),
  ),
);

String _dia(WidgetTester tester) =>
    fechaEsperada(tester, AgendaReal, DateTime(2026, 11, 27));

void main() {
  testWidgets('CA_040_27 muestra visitas del servidor sin inventar ubicación', (
    tester,
  ) async {
    await _montar(tester, _Agenda());
    await tester.pumpAndSettle();
    expect(find.text('${_dia(tester)} · 12:00'), findsOneWidget);
    expect(
      find.text('La ubicación de las visitas no está disponible en el mapa.'),
      findsOneWidget,
    );
  });

  testWidgets('permite reintentar un error y muestra agenda vacía', (
    tester,
  ) async {
    final repo = _Agenda()..falla = true;
    await _montar(tester, repo);
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar tu agenda.'), findsOneWidget);
    repo
      ..falla = false
      ..vacia = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('No tienes visitas próximas.'), findsOneWidget);
  });

  testWidgets('CA_040_04 pide y muestra la siguiente página sin repetir', (
    tester,
  ) async {
    final repo = _Agenda()..paginar = true;
    await _montar(tester, repo);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver más visitas'));
    await tester.pumpAndSettle();
    expect(repo.cursorPedido, 'c2');
    expect(find.text('${_dia(tester)} · 12:00'), findsOneWidget);
    expect(find.text('${_dia(tester)} · 13:00'), findsOneWidget);
    expect(find.text('Ver más visitas'), findsNothing);
  });

  for (final (idioma, texto) in [
    ('es', 'No tienes permiso para hacer esto.'),
    ('en', "You don't have permission to do this."),
  ]) {
    testWidgets('CA_040_03 un 403 muestra el mensaje del catálogo en $idioma', (
      tester,
    ) async {
      final repo = _Agenda()..error = const AccesoDenegadoFailure();
      await _montar(tester, repo, idioma: idioma);
      await tester.pumpAndSettle();
      expect(find.text(texto), findsOneWidget);
      expect(find.textContaining('403'), findsNothing);
    });
  }

  testWidgets('CA_040_26 Trabajo: carga, falla, sin conexión, vacío y '
      'reintentar', (tester) async {
    final repo = _Agenda()..error = const ServicioNoDisponibleFailure();
    await _montar(tester, repo);
    expect(find.text('Cargando tu agenda…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar tu agenda.'), findsOneWidget);
    expect(
      find.text(
        'No pudimos conectar con Knock. Revisa tu conexión e inténtalo de '
        'nuevo.',
      ),
      findsOneWidget,
    );
    repo
      ..error = null
      ..vacia = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('No tienes visitas próximas.'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets('CA_040_35 en inglés los textos salen del ARB', (tester) async {
    await _montar(tester, _Agenda(), idioma: 'en');
    await tester.pumpAndSettle();
    expect(
      find.text('Visit locations are not available on the map.'),
      findsOneWidget,
    );
    expect(find.textContaining('At home'), findsOneWidget);
    expect(find.textContaining('Confirmed'), findsOneWidget);
    expect(find.text('Arrived'), findsNothing);
  });

  testWidgets('CA_040_36 la agenda cabe al 200 % y sus controles miden '
      '48 dp', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantica = tester.ensureSemantics();
    await _montar(tester, _Agenda()..paginar = true);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });

  testWidgets('CA_040_T01 la vista del técnico no ofrece «El técnico no se '
      'presentó»', (tester) async {
    await _montar(tester, _Agenda());
    await tester.pumpAndSettle();
    expect(find.text('El técnico no se presentó'), findsNothing);
    expect(find.text('El cliente no estaba'), findsOneWidget);
  });

  VisitaAgenda item(String id, String estado, ZonaDeAgenda? zona) =>
      VisitaAgenda(
        id: id,
        estado: estado,
        modalidad: 'domicilio',
        fechaHora: DateTime.utc(2026, 12, 1, 16),
        dia: '2026-12-01',
        hora: '16:30',
        precio: null,
        zona: zona,
      );

  test('CA_040_E01 una visita y una solicitud nueva con zona dan dos pines '
      'con el estilo de la maqueta', () {
    final tocados = <String>[];
    final pines = marcadoresDeAgendaReal(
      [
        item('v1', 'confirmada', const ZonaDeAgenda(lat: 20.5, lng: -100.4)),
        item('n1', 'nueva', const ZonaDeAgenda(lat: 20.6, lng: -100.5)),
      ],
      seleccionada: 'v1',
      alTocar: (v) => tocados.add(v.id),
    );
    expect(pines.map((p) => p.id), ['v1', 'n1']);
    // Visita: la hora, sin icono (naranja); solicitud: «Nueva» con icono.
    expect(pines[0].texto, '16:30');
    expect(pines[0].icono, isNull);
    expect(pines[0].seleccionado, isTrue);
    expect(pines[1].texto, 'Nueva');
    expect(pines[1].icono, isNotNull);
    expect(pines[0].posicion?.latitude, 20.5);
    expect(pines[1].posicion?.longitude, -100.5);
    pines[1].alTocar();
    expect(tocados, ['n1']);
  });

  test('CA_040_E02 un elemento sin zona sigue en la lista y no en el mapa', () {
    final pines = marcadoresDeAgendaReal(
      [item('t1', 'confirmada', null)],
      seleccionada: null,
      alTocar: (_) {},
    );
    expect(pines, isEmpty);
  });

  testWidgets('CA_040_E02 con una zona ya no avisa que falta el mapa', (
    tester,
  ) async {
    final repo = _AgendaConZona();
    await _montar(tester, repo);
    await tester.pumpAndSettle();
    expect(
      find.text('La ubicación de las visitas no está disponible en el mapa.'),
      findsNothing,
    );
    expect(find.text('${_dia(tester)} · 12:00'), findsOneWidget);
  });
}

class _AgendaConZona extends _Agenda {
  @override
  Future<PaginaAgenda> listar({String? cursor}) async => PaginaAgenda([
    VisitaAgenda(
      id: 'v1',
      estado: 'confirmada',
      modalidad: 'domicilio',
      fechaHora: DateTime.utc(2026, 11, 27, 12),
      dia: '2026-11-27',
      hora: '12:00',
      precio: 100,
      zona: const ZonaDeAgenda(lat: 20.5, lng: -100.4),
    ),
  ], null);
}
