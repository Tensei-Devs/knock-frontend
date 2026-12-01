// Spec 036, enmienda 2026-11-27: «Tu perfil público» con datos reales
// (`GET` y `PUT /api/v1/tecnicos/me`) y, con KNOCK-302, la foto del perfil.
// Solo datos ficticios.
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/actividad.dart'
    show subidaDeFotoDePerfilProvider;
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/features/maqueta/datos.dart' show cats;
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/mi_perfil_real.dart';
import 'package:app/features/tecnico/data/horarios_repository_api.dart';
import 'package:app/features/tecnico/data/mi_perfil_repository_api.dart';
import 'package:app/features/tecnico/data/servicios_repository_api.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/horarios_json.dart';
import '../../soporte/mi_perfil_json.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

/// Responde el perfil, los horarios y una lista de servicios vacía; [perfil]
/// cambia la respuesta de `GET` y `PUT tecnicos/me`.
ApiFalsa _api({http.Response Function(PeticionApi p)? perfil}) => ApiFalsa(
  (p) => switch (p.ruta) {
    'tecnicos/me' => perfil?.call(p) ?? jsonOk(miPerfilJson()),
    'tecnicos/me/horarios' => jsonOk(semanaJson()),
    _ => jsonOk({'items': <Object?>[]}),
  },
);

Future<void> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  List<String> oficios = const ['plo'],
  List<Override> extra = const [],
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  maq.fijarOficios(oficios, error: false);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        conSesion(),
        solicitudesRealesActivasProvider.overrideWithValue(true),
        miPerfilRepositoryProvider.overrideWithValue(
          MiPerfilRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
        ),
        horariosRepositoryProvider.overrideWithValue(
          HorariosRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
        ),
        serviciosRepositoryProvider.overrideWithValue(
          ServiciosRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
        ),
        ...extra,
      ],
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: MiPerfilReal())),
      ),
    ),
  );
  await asentarMaqueta(tester);
}

Future<void> _elegirOficio(WidgetTester tester, String clave) async {
  final opcion = find.text(cats[clave]!.name);
  await tester.ensureVisible(opcion);
  await tester.tap(opcion);
  await asentarMaqueta(tester);
}

Finder _campo(String etiqueta) => find.ancestor(
  of: find.text(etiqueta),
  matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'FieldK'),
);

Finder _texto(String etiqueta) =>
    find.descendant(of: _campo(etiqueta), matching: find.byType(TextField));

Future<void> _guardar(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Guardar cambios'));
  await tester.tap(find.text('Guardar cambios'));
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_036_G01 abre con los datos guardados y el PUT lleva solo '
      'lo que cambió', (tester) async {
    final api = _api();
    await _montar(tester, api);

    expect(find.text('Ana Ficticia Pérez'), findsOneWidget);
    expect(find.text('Plomería Ficticia'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Reparo fugas y calentadores.'), findsOneWidget);
    expect(find.text('Dirección de tu taller'), findsNothing);

    await tester.enterText(_texto('Años de experiencia'), '7');
    await _guardar(tester);

    final puts = api.peticiones.where((p) => p.metodo == 'PUT').toList();
    expect(puts.map((p) => p.ruta), ['tecnicos/me']);
    expect(puts.single.json, {'anios': 7});
    // Después de guardar vuelve a leer el perfil del servidor.
    expect(
      api.llamadas.where((l) => l == 'GET tecnicos/me').length,
      greaterThanOrEqualTo(2),
    );
  });

  testWidgets('CA_036_G01 sin cambios no se envía nada', (tester) async {
    final api = _api();
    await _montar(tester, api);

    await _guardar(tester);

    expect(api.peticiones.where((p) => p.metodo == 'PUT'), isEmpty);
  });

  testWidgets('CA_036_G01 borrar el negocio y la descripción manda texto '
      'vacío para quitarlos', (tester) async {
    final api = _api();
    await _montar(tester, api);

    await tester.enterText(_texto('Nombre de tu negocio'), '');
    await tester.enterText(_texto('Sobre ti y tu trabajo'), '');
    await _guardar(tester);

    final put = api.peticiones.singleWhere((p) => p.metodo == 'PUT');
    expect(put.json, {'nombreNegocio': '', 'descripcion': ''});
  });

  testWidgets('un salto de línea en la descripción no llega al servidor', (
    tester,
  ) async {
    final api = _api();
    await _montar(tester, api);

    await tester.enterText(
      _texto('Sobre ti y tu trabajo'),
      'Reparo fugas.\nY calentadores.',
    );
    await _guardar(tester);

    final put = api.peticiones.singleWhere((p) => p.metodo == 'PUT');
    expect(put.json, {'descripcion': 'Reparo fugas. Y calentadores.'});
  });

  testWidgets('CA_036_G02 un 404 en la lectura no muestra el formulario', (
    tester,
  ) async {
    final api = _api(perfil: (_) => http.Response('', 404));
    await _montar(tester, api);

    expect(find.text('No encontramos tu perfil de técnico.'), findsOneWidget);
    expect(find.text('Guardar cambios'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('CA_036_G02 una falla en la lectura no muestra el formulario y '
      'Reintentar lo trae', (tester) async {
    var falla = true;
    final api = _api(
      perfil: (_) => falla ? http.Response('', 503) : jsonOk(miPerfilJson()),
    );
    await _montar(tester, api);
    expect(find.text('Guardar cambios'), findsNothing);

    falla = false;
    await tester.tap(find.text('Reintentar'));
    await asentarMaqueta(tester);

    expect(find.text('Guardar cambios'), findsOneWidget);
  });

  testWidgets('CA_036_30 CA_036_G01 cambiar los oficios envía solo la lista '
      'nueva y conserva los que no se ofrecen', (tester) async {
    final api = _api(
      perfil: (_) => jsonOk({
        ...miPerfilJson(),
        'oficios': ['plo', 'herreria'],
      }),
    );
    await _montar(tester, api, oficios: ['mec', 'plo', 'ele']);

    await _elegirOficio(tester, 'ele');
    await _elegirOficio(tester, 'plo');
    await _guardar(tester);

    final put = api.peticiones.singleWhere((p) => p.metodo == 'PUT');
    expect(put.json, {
      'oficios': ['herreria', 'ele'],
    });
  });

  testWidgets('CA_036_32 quitar todos los oficios no llega al servidor', (
    tester,
  ) async {
    final api = _api(
      perfil: (_) => jsonOk({
        ...miPerfilJson(),
        'oficios': ['plo'],
      }),
    );
    await _montar(tester, api);

    await _elegirOficio(tester, 'plo');
    await _guardar(tester);

    expect(find.text('Elige al menos un oficio'), findsOneWidget);
    expect(api.peticiones.where((p) => p.metodo == 'PUT'), isEmpty);
  });

  testWidgets('CA_036_32 un 422 del servidor conserva lo escrito', (
    tester,
  ) async {
    final api = _api(
      perfil: (p) => p.metodo == 'PUT'
          ? jsonOk({'code': 'validation_failed'}, estado: 422)
          : jsonOk(miPerfilJson()),
    );
    await _montar(tester, api);

    await tester.enterText(_texto('Nombre de tu negocio'), 'Fugas Ficticias');
    await _guardar(tester);

    expect(api.peticiones.last.metodo, 'PUT');
    expect(find.text('Fugas Ficticias'), findsOneWidget);
  });

  testWidgets('CA_036_32 un dato fuera de las reglas no llega al servidor', (
    tester,
  ) async {
    final api = _api();
    await _montar(tester, api);

    await tester.enterText(_texto('Años de experiencia'), '99');
    await _guardar(tester);

    expect(find.text('Escribe un número de 0 a 60'), findsOneWidget);
    expect(api.peticiones.where((p) => p.metodo == 'PUT'), isEmpty);
  });

  testWidgets('en taller se edita la dirección y no el radio', (tester) async {
    final api = _api(
      perfil: (_) => jsonOk(
        miPerfilJson(
          atencion: 'taller',
          radioKm: null,
          direccionTaller: 'Calle Ficticia 1, Centro',
        ),
      ),
    );
    await _montar(tester, api);

    expect(find.text('Calle Ficticia 1, Centro'), findsOneWidget);
    expect(find.text('Hasta dónde vas'), findsNothing);
  });

  group('KNOCK-302 la foto del perfil', () {
    const ruta = '/privado/foto-perfil.jpg';
    const subida = 'https://cdn.knock.test/perfil/abc123.webp';

    /// La subida encendida, el selector que devuelve [elegidas] y una subida
    /// falsa que anota la ruta y responde con [subir].
    List<Override> foto(
      List<String> subidas, {
      List<String> elegidas = const [ruta],
      Future<String> Function()? subir,
    }) => [
      subidaDeFotosActivaProvider.overrideWithValue(true),
      elegirFotoDePerfilProvider.overrideWithValue(() async => elegidas),
      subidaDeFotoDePerfilProvider.overrideWithValue((r) async {
        subidas.add(r);
        return subir == null ? subida : subir();
      }),
    ];

    Future<void> tocar(WidgetTester tester, String texto) async {
      await tester.ensureVisible(find.text(texto));
      await tester.tap(find.text(texto));
      await asentarMaqueta(tester);
    }

    List<PeticionApi> puts(ApiFalsa api) =>
        api.peticiones.where((p) => p.metodo == 'PUT').toList();

    testWidgets('con la subida apagada no se ofrece', (tester) async {
      final api = _api();
      await _montar(tester, api);

      expect(find.text('Subir foto'), findsNothing);
      expect(
        find.text('Tu foto se cambia después; aquí no se toca.'),
        findsOne,
      );
    });

    testWidgets('CA_036_30 sube la foto elegida y guarda solo su dirección, '
        'sin tocar lo escrito', (tester) async {
      final api = _api();
      final subidas = <String>[];
      await _montar(tester, api, extra: foto(subidas));

      await tester.enterText(_texto('Nombre de tu negocio'), 'Sin guardar');
      await tocar(tester, 'Subir foto');

      expect(subidas, [ruta]);
      expect(puts(api).single.json, {'fotoUrl': subida});
      expect(find.text('Cambiar foto'), findsOneWidget);
      expect(find.text('Sin guardar'), findsOneWidget);
    });

    testWidgets('con foto guardada ofrece cambiarla', (tester) async {
      final api = _api(
        perfil: (_) => jsonOk({...miPerfilJson(), 'fotoUrl': subida}),
      );
      await _montar(tester, api, extra: foto([]));

      expect(find.text('Cambiar foto'), findsOneWidget);
      expect(find.text('Subir foto'), findsNothing);
    });

    testWidgets('si no se elige ninguna, no sube ni guarda nada', (
      tester,
    ) async {
      final api = _api();
      final subidas = <String>[];
      await _montar(tester, api, extra: foto(subidas, elegidas: const []));

      await tocar(tester, 'Subir foto');

      expect(subidas, isEmpty);
      expect(puts(api), isEmpty);
    });

    testWidgets('CA_036_32 si la subida falla no se guarda el perfil', (
      tester,
    ) async {
      final api = _api();
      await _montar(
        tester,
        api,
        extra: foto([], subir: () => throw const FotoNoValidaFailure()),
      );

      await tocar(tester, 'Subir foto');

      expect(puts(api), isEmpty);
      expect(find.text('Subir foto'), findsOneWidget);
    });

    testWidgets('CA_036_32 un 422 al guardar la foto la deja como estaba', (
      tester,
    ) async {
      final api = _api(
        perfil: (p) => p.metodo == 'PUT'
            ? jsonOk({'code': 'validation_failed'}, estado: 422)
            : jsonOk(miPerfilJson()),
      );
      await _montar(tester, api, extra: foto([]));

      await tocar(tester, 'Subir foto');

      expect(puts(api), hasLength(1));
      expect(find.text('Subir foto'), findsOneWidget);
    });
  });
}
