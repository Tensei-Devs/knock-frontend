// Specs 036 (TEC-05 a TEC-07) y 037 (SRV-01): el perfil público de un técnico
// real. Solo datos ficticios.
import 'dart:async';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/features/inicio/data/zona_repository_api.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/perfil_publico_real.dart';
import 'package:app/features/tecnico/data/perfil_publico_repository_api.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _perfil = {
  'id': 't-1',
  'nombre': 'Experto Uno',
  'nombreNegocio': 'Taller Uno',
  'fotoUrl': null,
  'verificacion': 'verificado',
  'calificacion': 4.7,
  'anios': 5,
  'descripcionCorta': 'Arreglos de agua',
  'oficios': ['plo'],
  'detalle': {
    'descripcion': 'Arreglos de agua y boiler',
    'atencion': 'domicilio',
    'radioKm': 8,
    'coloniaId': 'col-1',
    'disponibleHoy': true,
  },
};

const _zona = {
  'enCobertura': true,
  'ciudadPiloto': 'Tula de Allende',
  'colonias': [
    {
      'id': 'col-1',
      'nombre': 'Col. Centro',
      'cp': '42800',
      'municipio': 'Tula de Allende',
    },
  ],
};

Map<String, Object?> _foto(String id) => {
  'id': id,
  'url': 'https://almacen.knock.test/$id',
  'creadoEn': '2026-11-20T18:00:00Z',
};

http.Response _bien(PeticionApi p) => switch (p.ruta) {
  'tecnicos/t-1' => jsonOk(_perfil),
  'tecnicos/t-1/servicios' => jsonOk({
    'items': [
      {
        'id': 's-1',
        'nombre': 'Cambio de llave',
        'detalle': null,
        'precioReferencia': 350,
        'oficio': 'plo',
      },
    ],
  }),
  'tecnicos/t-1/llega-a-mi-colonia' => jsonOk({'atiende': true}),
  'tecnicos/t-1/fotos-trabajos' => jsonOk({
    'fotos': p.url.queryParameters['cursor'] == null
        ? [_foto('f1')]
        : [_foto('f1'), _foto('f2')],
    'nextCursor': p.url.queryParameters['cursor'] == null ? 'c1' : null,
  }),
  _ => jsonOk(_zona),
};

Future<ProviderContainer> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  bool conSesionIniciada = true,
  String idioma = 'es',
}) async {
  maq.user
    ..col = 'Col. Centro'
    ..cp = '42800';
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        conSesion(),
        perfilPublicoRepositoryProvider.overrideWithValue(
          PerfilPublicoRepositoryApi(
            transporte: api.cliente,
            url: urlApiPrueba,
          ),
        ),
        zonasRepositoryProvider.overrideWithValue(
          ZonaRepositoryApi(
            transporte: api.cliente,
            url: urlApiPrueba,
            almacen: AlmacenCacheEnMemoria(),
          ),
        ),
      ],
      child: MaterialApp(
        locale: Locale(idioma),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PerfilPublicoReal(
              tecnicoId: 't-1',
              conSesion: conSesionIniciada,
            ),
          ),
        ),
      ),
    ),
  );
  await asentarMaqueta(tester);
  return ProviderScope.containerOf(
    tester.element(find.byType(PerfilPublicoReal)),
  );
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_036_17_21_25 perfil, colonia, servicios y fotos del '
      'servidor', (tester) async {
    final api = ApiFalsa(_bien);
    await _montar(tester, api);

    expect(find.text('Taller Uno'), findsOneWidget);
    expect(find.text('Arreglos de agua y boiler'), findsOneWidget);
    expect(find.text('Disponible hoy'), findsOneWidget);
    expect(find.text('Sí atiende Col. Centro'), findsOneWidget);
    expect(find.text('Cambio de llave'), findsOneWidget);
    expect(find.text(r'desde $350'), findsOneWidget);
    // El resumen de la sección plegable, como en la maqueta.
    expect(find.text(r'1 servicio · desde $350'), findsOneWidget);
    expect(find.text('¿Qué hace?'), findsOneWidget);
    expect(
      api.peticiones
          .singleWhere((p) => p.ruta.endsWith('llega-a-mi-colonia'))
          .url
          .queryParameters,
      {'colonia': 'col-1'},
    );
  });

  testWidgets('CA_036_28 pide más fotos con el cursor y no las repite', (
    tester,
  ) async {
    final api = ApiFalsa(_bien);
    await _montar(tester, api);
    await tester.ensureVisible(find.text('Ver más fotos'));
    await tester.tap(find.text('Ver más fotos'));
    await asentarMaqueta(tester);

    expect(find.byType(Image), findsNWidgets(2));
    expect(find.text('Ver más fotos'), findsNothing);
  });

  testWidgets('CA_036_19_23_27 un 404 dice que ya no está disponible', (
    tester,
  ) async {
    await _montar(
      tester,
      ApiFalsa(
        (p) =>
            p.ruta.startsWith('zonas') ? jsonOk(_zona) : http.Response('', 404),
      ),
    );

    expect(find.text('Ese técnico ya no está disponible.'), findsNWidgets(4));
  });

  testWidgets('CA_036_20_52 sin conexión: Reintentar sin copia y, con copia, '
      'la copia con su fecha', (tester) async {
    var sinRed = true;
    final api = ApiFalsa((p) {
      if (sinRed) throw http.ClientException('sin red');
      return _bien(p);
    });
    final c = await _montar(tester, api, conSesionIniciada: false);
    expect(find.textContaining('No pudimos conectar'), findsOneWidget);

    sinRed = false;
    await tester.tap(find.text('Reintentar'));
    await asentarMaqueta(tester);
    expect(find.text('Taller Uno'), findsOneWidget);

    sinRed = true;
    c.invalidate(perfilPublicoProvider('t-1'));
    await asentarMaqueta(tester);

    expect(find.textContaining('puede estar desactualizada'), findsOneWidget);
    expect(find.text('Taller Uno'), findsOneWidget);
  });

  for (final idioma in ['es', 'en']) {
    for (final (criterio, ruta) in [
      ('CA_036_23', 'llega-a-mi-colonia'),
      ('CA_036_27', 'fotos-trabajos'),
    ]) {
      testWidgets('$criterio ($idioma) un 404 de $ruta dice que el técnico ya '
          'no está', (tester) async {
        final l = lookupAppLocalizations(Locale(idioma));
        await _montar(
          tester,
          ApiFalsa(
            (p) => p.ruta.endsWith(ruta) ? http.Response('', 404) : _bien(p),
          ),
          idioma: idioma,
        );

        expect(find.text(l.tecnicoNoDisponible), findsOneWidget);
      });
    }
  }

  for (final (criterio, ruta, visible) in [
    ('CA_036_24', 'llega-a-mi-colonia', 'Sí atiende Col. Centro'),
    ('CA_036_29', 'fotos-trabajos', 'Fotos de sus trabajos'),
  ]) {
    testWidgets('$criterio al volver sin conexión muestra la copia de $ruta '
        'con su fecha', (tester) async {
      var sinRed = false;
      final api = ApiFalsa((p) {
        if (sinRed && p.ruta.endsWith(ruta)) {
          throw http.ClientException('sin red');
        }
        return _bien(p);
      });
      final c = await _montar(tester, api);
      expect(find.textContaining('desactualizada'), findsNothing);

      sinRed = true;
      if (ruta == 'fotos-trabajos') {
        c.invalidate(fotosDeTrabajosProvider('t-1'));
      } else {
        c.invalidate(llegaAMiColoniaProvider(('t-1', 'col-1')));
      }
      await asentarMaqueta(tester);

      expect(find.textContaining('desactualizada'), findsOneWidget);
      expect(find.text(visible), findsOneWidget);
      if (ruta == 'fotos-trabajos') {
        expect(find.byType(Image), findsOneWidget);
      }
    });
  }

  testWidgets('CA_036_52 perfil: carga, falla y sin conexión con su texto y '
      'Reintentar', (tester) async {
    final espera = Completer<http.Response>();
    var fase = 'carga';
    final api = ApiFalsa(
      (p) => switch (fase) {
        'carga' => espera.future,
        'sin red' => throw http.ClientException('sin red'),
        _ => _bien(p),
      },
    );
    final l = lookupAppLocalizations(const Locale('es'));
    await _montar(tester, api, conSesionIniciada: false);
    expect(find.text(l.tecnicoCargando), findsOneWidget);

    espera.complete(http.Response('', 500));
    await asentarMaqueta(tester);
    expect(find.text(l.errorSinConexion), findsOneWidget);

    fase = 'sin red';
    await tester.tap(find.text(l.tecnicoReintentar));
    await asentarMaqueta(tester);
    expect(find.text(l.errorSinConexion), findsOneWidget);

    fase = 'datos';
    await tester.tap(find.text(l.tecnicoReintentar));
    await asentarMaqueta(tester);
    expect(find.text('Taller Uno'), findsOneWidget);
  });

  testWidgets('CA_036_52 sin servicios ni fotos lo dice y Reintentar vuelve a '
      'pedirlos', (tester) async {
    var vacio = true;
    final api = ApiFalsa((p) {
      if (vacio && p.ruta.endsWith('/servicios')) {
        return jsonOk({'items': <Object?>[]});
      }
      if (vacio && p.ruta.endsWith('/fotos-trabajos')) {
        return jsonOk({'fotos': <Object?>[], 'nextCursor': null});
      }
      return _bien(p);
    });
    final l = lookupAppLocalizations(const Locale('es'));
    await _montar(tester, api);
    expect(find.text(l.tecnicoSinServicios), findsOneWidget);
    expect(find.text(l.tecnicoSinFotos), findsOneWidget);
    expect(find.text(l.tecnicoReintentar), findsNWidgets(2));

    vacio = false;
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text(l.tecnicoReintentar).first);
      await tester.tap(find.text(l.tecnicoReintentar).first);
      await asentarMaqueta(tester);
    }

    expect(find.text('Cambio de llave'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('CA_036_17 sin sesión solo pide el resumen', (tester) async {
    final api = ApiFalsa(_bien);
    await _montar(tester, api, conSesionIniciada: false);

    expect(api.llamadas, ['GET tecnicos/t-1']);
  });

  testWidgets('CA_036_59 con texto al 200 % no se desborda y es/en tienen las '
      'mismas claves', (tester) async {
    fijarPantalla(tester, escalaDeTexto: 2);
    await _montar(tester, ApiFalsa(_bien));

    expect(tester.takeException(), isNull);
    expect(
      leerArb('es').keys.where((k) => k.startsWith('tecnico')).toSet(),
      leerArb('en').keys.where((k) => k.startsWith('tecnico')).toSet(),
    );
  });

  testWidgets('KNOCK-302 la foto que subió el técnico se ve en su perfil '
      'público', (tester) async {
    final semantica = tester.ensureSemantics();
    final api = ApiFalsa(
      (p) => p.ruta == 'tecnicos/t-1'
          ? jsonOk({..._perfil, 'fotoUrl': 'https://cdn.knock.test/p/t1.webp'})
          : _bien(p),
    );
    await _montar(tester, api);

    expect(find.bySemanticsLabel(RegExp('Foto del técnico')), findsOneWidget);
    final imagen = tester.widget<Image>(find.byType(Image).first);
    expect(
      (imagen.image as NetworkImage).url,
      'https://cdn.knock.test/p/t1.webp',
    );
    semantica.dispose();
  });

  testWidgets('KNOCK-302 sin foto no se dibuja ninguna', (tester) async {
    final semantica = tester.ensureSemantics();
    await _montar(tester, ApiFalsa(_bien), conSesionIniciada: false);

    expect(find.bySemanticsLabel(RegExp('Foto del técnico')), findsNothing);
    semantica.dispose();
  });
}
