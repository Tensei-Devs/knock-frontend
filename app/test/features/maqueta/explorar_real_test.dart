// Spec 036 (TEC-14) y spec 045 (enmienda 1): Explorar en la maqueta con los
// bloques reales: carga, error con Reintentar, vacío, la copia sin conexión
// con su fecha, el filtro de los chips y las tarjetas de técnicos.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/explorar/explorar.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/explorar_real.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/preparar_maqueta.dart';

class _Repo implements ExplorarRepository {
  _Repo({this.datos});

  Explorar? datos;
  bool falla = false;
  final filtros = <FiltroExplorar>[];

  @override
  Future<Explorar> cargar(FiltroExplorar filtro) async {
    filtros.add(filtro);
    if (falla) throw const ServicioNoDisponibleFailure();
    return datos ??
        Explorar(
          filtro: filtro,
          serviciosPopulares: const [],
          mejorCalificados: const [],
          ideas: const [],
        );
  }
}

class _Perfiles implements PerfilPublicoRepository {
  final pedidos = <String>[];

  @override
  Future<PerfilPublico> perfil(String id) async {
    pedidos.add(id);
    throw const ServicioNoDisponibleFailure();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _tecnico = TecnicoDestacado(
  id: 't1',
  nombre: 'Taller Demo',
  verificacion: 'completa',
  oficios: ['mec'],
  calificacion: 4.8,
  anios: 12,
);

const _lleno = Explorar(
  filtro: FiltroExplorar.todo,
  serviciosPopulares: [
    ServicioPopular(clave: 'mec', nombre: 'Mecánica', tecnicos: 3),
  ],
  mejorCalificados: [_tecnico],
  ideas: [IdeaExplorar(clave: 'ele', nombre: 'Electricidad')],
);

Future<List<(String, String)>> _montar(
  WidgetTester tester,
  _Repo repo, {
  String? oficio,
  bool asentar = true,
  PerfilPublicoRepository? perfiles,
}) async {
  final pedidos = <(String, String)>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        explorarRepositoryProvider.overrideWithValue(repo),
        if (perfiles != null)
          perfilPublicoRepositoryProvider.overrideWithValue(perfiles),
        relojExplorarProvider.overrideWithValue(
          () => DateTime(2026, 11, 25, 9, 5),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ExplorarReal(
              oficio: oficio,
              alPedir: (o, t) => pedidos.add((o, t)),
            ),
          ),
        ),
      ),
    ),
  );
  if (asentar) await tester.pumpAndSettle();
  return pedidos;
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_036_49 muestra los bloques que mandó el servidor', (
    tester,
  ) async {
    final pedidos = await _montar(tester, _Repo(datos: _lleno));

    expect(find.text('Servicios populares'), findsOneWidget);
    expect(find.text('3 expertos'), findsOneWidget);
    expect(find.text('Mejor calificados'), findsOneWidget);
    expect(find.text('Taller Demo'), findsOneWidget);
    expect(find.text('★ 4.8 · 12 años'), findsOneWidget);
    // Sin sesión no llegan estos bloques: no se inventan.
    expect(find.text('Trabajos reales'), findsNothing);
    expect(find.text('Cerca de ti'), findsNothing);

    await tester.tap(find.text('Pedir cotización'));
    await tester.tap(find.text('3 expertos'));
    expect(pedidos.map((p) => p.$1), ['ele', 'mec']);
  });

  testWidgets('TC-HU-014-02 un servicio popular pide la solicitud con la '
      'categoría y el texto llenos; una idea solo con la categoría', (
    tester,
  ) async {
    final pedidos = await _montar(tester, _Repo(datos: _lleno));

    await tester.tap(find.text('3 expertos'));
    await tester.tap(find.text('Pedir cotización'));

    expect(pedidos, [('mec', 'Mecánica'), ('ele', '')]);
  });

  testWidgets('CA_036_49 el chip elegido manda su filtro', (tester) async {
    final repo = _Repo();
    await _montar(tester, repo, oficio: 'plo');
    expect(repo.filtros, [FiltroExplorar.agua]);
  });

  testWidgets('CA_036_49 sin nada que mostrar, lo dice', (tester) async {
    await _montar(tester, _Repo());
    expect(
      find.text('Todavía no hay expertos para mostrar aquí.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'CA_036_49 si falla, muestra el error y Reintentar vuelve a pedir',
    (tester) async {
      final repo = _Repo()..falla = true;
      await _montar(tester, repo);
      expect(find.textContaining('No pudimos cargar Explorar'), findsOneWidget);

      repo
        ..falla = false
        ..datos = _lleno;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(repo.filtros, hasLength(2));
      expect(find.text('Servicios populares'), findsOneWidget);
    },
  );

  testWidgets(
    'CA_036_45 sin conexión muestra la última copia con su fecha y aviso',
    (tester) async {
      final repo = _Repo(datos: _lleno);
      await _montar(tester, repo);

      repo.falla = true;
      final contenedor = ProviderScope.containerOf(
        tester.element(find.byType(ExplorarReal)),
      );
      contenedor.invalidate(explorarProvider(FiltroExplorar.todo));
      await tester.pumpAndSettle();

      expect(find.textContaining('Sin conexión'), findsOneWidget);
      expect(find.textContaining('25/11 a las 09:05'), findsOneWidget);
      expect(find.text('Taller Demo'), findsOneWidget);
    },
  );

  testWidgets('CA_036_53 trabajos reales: sin fotos lo dice y Reintentar '
      'vuelve a pedir', (tester) async {
    final l = lookupAppLocalizations(const Locale('es'));
    final repo = _Repo(
      datos: const Explorar(
        filtro: FiltroExplorar.todo,
        serviciosPopulares: [],
        mejorCalificados: [_tecnico],
        ideas: [],
        trabajosReales: [],
      ),
    );
    await _montar(tester, repo);
    expect(find.text('Trabajos reales'), findsOneWidget);
    expect(find.text(l.tecnicosSinTrabajos), findsOneWidget);

    repo.datos = Explorar(
      filtro: FiltroExplorar.todo,
      serviciosPopulares: const [],
      mejorCalificados: const [],
      ideas: const [],
      trabajosReales: [
        FotoTrabajo(
          id: 'f1',
          url: 'https://almacen.knock.test/f1',
          creadoEn: DateTime.utc(2026, 11, 20),
        ),
      ],
    );
    await tester.tap(find.text(l.tecnicoReintentar));
    await tester.pumpAndSettle();

    expect(repo.filtros, hasLength(2));
    expect(find.text(l.tecnicosSinTrabajos), findsNothing);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('CA_036_53 trabajos reales: cargando, falla y sin conexión', (
    tester,
  ) async {
    final repo = _Repo()..falla = true;
    await _montar(tester, repo, asentar: false);
    expect(find.text('Cargando lo que hay cerca de ti…'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.textContaining('Revisa tu conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets(
    'CA_036_53 trabajos reales: foto, título, técnico y calificación; '
    'un perfil que no responde se avisa',
    (tester) async {
      final l = lookupAppLocalizations(const Locale('es'));
      final perfiles = _Perfiles();
      final avisos = <String>[];
      final escucha = maq.avisos.stream.listen((a) => avisos.add(a.msg));
      addTearDown(escucha.cancel);
      FotoTrabajo foto(String id, {String? titulo, double? calificacion}) =>
          FotoTrabajo(
            id: id,
            url: 'https://almacen.knock.test/$id',
            creadoEn: DateTime.utc(2026, 11, 20),
            titulo: titulo,
            tecnicoId: 't-$id',
            tecnicoNombre: 'Taller Demo',
            calificacion: calificacion,
          );
      await _montar(
        tester,
        _Repo(
          datos: Explorar(
            filtro: FiltroExplorar.todo,
            serviciosPopulares: const [],
            mejorCalificados: const [],
            ideas: const [],
            trabajosReales: [
              foto('f1', titulo: 'Cambio de llave', calificacion: 4.5),
              foto('f2'),
            ],
          ),
        ),
        perfiles: perfiles,
      );

      expect(find.text('Cambio de llave'), findsOneWidget);
      expect(find.text('Taller Demo · ★ 4.5'), findsOneWidget);
      expect(
        find.text('Taller Demo · ${l.explorarTecnicoNuevo}'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cambio de llave'));
      await tester.pumpAndSettle();

      expect(perfiles.pedidos, ['t-f1']);
      expect(avisos, [l.explorarPerfilNoDisponible]);
    },
  );

  testWidgets(
    'CA_036_59 las tarjetas miden al menos 48 y se anuncian con nombre',
    (tester) async {
      final semantica = tester.ensureSemantics();
      await _montar(tester, _Repo(datos: _lleno));

      expect(
        find.bySemanticsLabel('Taller Demo, verificado, ★ 4.8'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Mecánica, 3 expertos'), findsOneWidget);
      for (final texto in ['Taller Demo', '3 expertos']) {
        final tarjeta = find.ancestor(
          of: find.text(texto),
          matching: find.byType(InkWell),
        );
        expect(tester.getSize(tarjeta).height, greaterThanOrEqualTo(48));
      }
      semantica.dispose();
    },
  );
}
