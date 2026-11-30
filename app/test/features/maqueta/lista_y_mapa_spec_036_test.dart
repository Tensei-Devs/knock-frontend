// Spec 036: la lista de Inicio (TEC-02) y el mapa (TEC-04) con sus estados,
// sus errores del catálogo, sus páginas y la última copia sin conexión. Solo
// datos ficticios.
import 'dart:async';

import 'package:app/features/maqueta/lista_tecnicos_reales.dart';
import 'package:app/features/maqueta/mapa_tecnicos_real.dart';
import 'package:app/features/tecnico/data/buscar_tecnicos_repository_api.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/preparar_maqueta.dart';

const ConsultaMapa _zona = (
  norte: '20.1000',
  sur: '20.0000',
  este: '-99.3000',
  oeste: '-99.4000',
  zoom: '14',
  oficio: null,
);

final _fecha = DateTime(2026, 11, 25);

Map<String, Object?> _tecnico(String id) => {
  'id': id,
  'nombre': 'Experto $id',
  'verificacion': 'basica',
  'oficios': ['plo'],
};

http.Response _pagina(List<String> ids, [String? cursor]) => jsonOk({
  'tecnicos': [for (final id in ids) _tecnico(id)],
  'nextCursor': cursor,
});

AppLocalizations _textos(String idioma) =>
    lookupAppLocalizations(Locale(idioma));

/// Monta [hijo]; con el valor devuelto en falso se cierra y se puede reabrir.
Future<ValueNotifier<bool>> _montar(
  WidgetTester tester,
  ApiFalsa api,
  Widget hijo, {
  String idioma = 'es',
  bool asentar = true,
}) async {
  final visible = ValueNotifier(true);
  addTearDown(visible.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        buscarTecnicosRepositoryProvider.overrideWithValue(
          BuscarTecnicosRepositoryApi(
            transporte: api.cliente,
            url: urlApiPrueba,
          ),
        ),
        relojPerfilProvider.overrideWithValue(() => _fecha),
      ],
      child: MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ValueListenableBuilder(
              valueListenable: visible,
              builder: (_, ver, _) => ver ? hijo : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    ),
  );
  await (asentar ? tester.pumpAndSettle() : tester.pump());
  return visible;
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

Future<void> _reabrir(WidgetTester tester, ValueNotifier<bool> visible) async {
  visible.value = false;
  await tester.pumpAndSettle();
  visible.value = true;
  await tester.pumpAndSettle();
}

void main() {
  prepararPruebasDeMaqueta();

  for (final idioma in ['es', 'en']) {
    testWidgets('CA_036_06 ($idioma) un 422 de la lista dice el texto del '
        'catálogo y conserva el filtro elegido', (tester) async {
      final api = ApiFalsa(
        (p) => p.url.queryParameters.containsKey('soloVerificados')
            ? http.Response('', 422)
            : _pagina(['1']),
      );
      final l = _textos(idioma);
      await _montar(tester, api, const ListaTecnicosReales(), idioma: idioma);

      await _tocar(tester, l.busquedaSoloVerificados);

      expect(find.text(l.errorDatosRechazados), findsOneWidget);
      expect(
        tester
            .widget<FilterChip>(
              find.widgetWithText(FilterChip, l.busquedaSoloVerificados),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('CA_036_15 ($idioma) un 422 del mapa dice el texto del '
        'catálogo y ofrece reintentar', (tester) async {
      final l = _textos(idioma);
      await _montar(
        tester,
        ApiFalsa((_) => http.Response('', 422)),
        const EstadoDelMapaReal(consulta: _zona),
        idioma: idioma,
      );

      expect(find.text(l.errorDatosRechazados), findsOneWidget);
      expect(find.text(l.busquedaReintentar), findsOneWidget);
    });
  }

  testWidgets('CA_036_07 pide la página siguiente con el cursor y no repite', (
    tester,
  ) async {
    final api = ApiFalsa(
      (p) => p.url.queryParameters['cursor'] == null
          ? _pagina(['1'], 'c1')
          : _pagina(['1', '2']),
    );
    final l = _textos('es');
    await _montar(tester, api, const ListaTecnicosReales());

    await _tocar(tester, l.busquedaCargarMas);

    expect(api.peticiones.last.url.queryParameters['cursor'], 'c1');
    expect(find.text('Experto 1'), findsOneWidget);
    expect(find.text('Experto 2'), findsOneWidget);
    expect(find.text(l.busquedaCargarMas), findsNothing);
  });

  testWidgets('CA_036_08 al volver sin conexión muestra la última copia de la '
      'lista con su fecha y el aviso', (tester) async {
    var sinRed = false;
    final api = ApiFalsa((_) {
      if (sinRed) throw http.ClientException('sin red');
      return _pagina(['1'], 'c1');
    });
    final l = _textos('es');
    final visible = await _montar(tester, api, const ListaTecnicosReales());

    sinRed = true;
    await _reabrir(tester, visible);

    expect(find.text('Experto 1'), findsOneWidget);
    expect(find.text(l.tecnicoCopia(_fecha)), findsOneWidget);
    // Una copia no se sigue paginando.
    expect(find.text(l.busquedaCargarMas), findsNothing);

    sinRed = false;
    await _tocar(tester, l.busquedaReintentar);
    expect(find.text(l.tecnicoCopia(_fecha)), findsNothing);
  });

  testWidgets('CA_036_47 lista: carga, vacío, falla y sin conexión, cada uno '
      'con su texto y Reintentar', (tester) async {
    final espera = Completer<http.Response>();
    var fase = 'carga';
    final api = ApiFalsa(
      (_) => switch (fase) {
        'carga' => espera.future,
        'sin red' => throw http.ClientException('sin red'),
        'falla' => http.Response('', 503),
        _ => _pagina(['1']),
      },
    );
    final l = _textos('es');
    await _montar(tester, api, const ListaTecnicosReales(), asentar: false);
    expect(find.text(l.busquedaCargando), findsOneWidget);

    espera.complete(_pagina([]));
    await tester.pumpAndSettle();
    expect(find.text(l.busquedaSinResultados), findsOneWidget);

    fase = 'falla';
    await _tocar(tester, l.busquedaReintentar);
    // La lista vacía quedó como copia: sin conexión se muestra con su aviso.
    expect(find.text(l.tecnicoCopia(_fecha)), findsOneWidget);

    // Otro filtro, sin copia que mostrar.
    await _tocar(tester, l.tecnicoDisponibleHoy);
    expect(find.text(l.busquedaNoDisponible), findsOneWidget);

    fase = 'sin red';
    await _tocar(tester, l.busquedaReintentar);
    expect(find.text(l.errorSinConexion), findsOneWidget);

    fase = 'datos';
    await _tocar(tester, l.busquedaReintentar);
    expect(find.text('Experto 1'), findsOneWidget);
  });

  testWidgets('CA_036_16 al volver sin conexión el mapa usa la última copia '
      'con su fecha y el aviso', (tester) async {
    var sinRed = false;
    final api = ApiFalsa((_) {
      if (sinRed) throw http.ClientException('sin red');
      return jsonOk({
        'grupos': [
          {'latitud': 20.05, 'longitud': -99.34, 'cantidad': 4},
        ],
      });
    });
    final l = _textos('es');
    final visible = await _montar(
      tester,
      api,
      const EstadoDelMapaReal(consulta: _zona),
    );

    sinRed = true;
    await _reabrir(tester, visible);

    expect(find.text(l.tecnicoCopia(_fecha)), findsOneWidget);
    expect(find.text(l.busquedaReintentar), findsOneWidget);
    final contenedor = ProviderScope.containerOf(
      tester.element(find.byType(EstadoDelMapaReal)),
    );
    expect(
      contenedor
          .read(mapaTecnicosControllerProvider(_zona))
          .value
          ?.datos
          .single
          .cantidad,
      4,
    );
  });
}
