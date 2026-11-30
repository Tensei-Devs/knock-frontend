// Spec 042: respuestas, errores por código, estados, idiomas y accesibilidad
// de las pantallas del asistente. Solo datos ficticios.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/config/asistente_ia.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/asistente/asistente.dart';
import 'package:app/features/asistente/data/asistente_repository_api.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../soporte/accesibilidad.dart';
import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _resumen = <String, Object?>{
  'sabe': ['Gotea'],
  'porConfirmar': ['Medida'],
  'queLlevar': ['Cinta'],
  'origen': 'proveedor',
  'generadoPorIa': true,
};

const _borrador = <String, Object?>{
  'precioSugerido': 350,
  'tiempoEstimado': '1 hora',
  'dia': 'Lunes',
  'nota': 'Nota ficticia',
  'explicacion': 'Según la conversación',
  'origen': 'proveedor',
  'generadoPorIa': true,
};

const _rango = <String, Object?>{
  'minimo': 200,
  'maximo': 400,
  'muestras': 8,
  'fuente': 'mercado',
};

const _bitacora = <String, Object?>{
  'solicitudId': 's-1',
  'sabe': ['Gotea'],
  'porConfirmar': ['Medida'],
  'queLlevar': ['Cinta'],
  'actualizadaEn': '2026-11-26T10:00:00Z',
};

const _turno = <String, Object?>{
  'categoria': 'plomeria',
  'mensaje': 'Respuesta ficticia',
  'pideFoto': true,
  'seguridad': 'Cierra la llave',
  'origen': 'proveedor',
  'generadoPorIa': true,
};

const _consulta = (oficio: 'plomeria', tipoTrabajo: 'fijo');

/// Los campos que el contrato vendorizado declara para un esquema.
Set<String> _delContrato(String esquema) {
  final contrato = jsonDecode(
    File('../contracts/openapi.v1.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final componentes = contrato['components']! as Map<String, Object?>;
  final esquemas = componentes['schemas']! as Map<String, Object?>;
  final definicion = esquemas[esquema]! as Map<String, Object?>;
  return (definicion['properties']! as Map<String, Object?>).keys.toSet();
}

AsistenteRepositoryApi _repo(ApiFalsa api) => AsistenteRepositoryApi(
  transporte: api.transporte,
  url: urlApiPrueba,
  cache: AlmacenCacheEnMemoria(),
);

http.Response _error(int estado, [String? codigo]) => http.Response(
  codigo == null ? '' : '{"code":"$codigo"}',
  estado,
  headers: {if (estado == 429) 'retry-after': '60'},
);

/// Monta [hijo] en [idioma]; con [ruta] monta las rutas reales del técnico.
Future<void> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  Widget? hijo,
  String? ruta,
  String idioma = 'es',
}) async {
  final repo = _repo(api);
  final router = GoRouter(
    initialLocation: ruta == null ? '/' : '/$ruta',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => hijo == null
            ? const SizedBox.shrink()
            : Scaffold(body: SingleChildScrollView(child: hijo)),
        routes: rutasAsistente(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        conSesion(),
        asistenteIaActivoProvider.overrideWithValue(true),
        solicitudesRealesActivasProvider.overrideWithValue(true),
        asistenteRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        locale: Locale(idioma),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await asentarMaqueta(tester);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

List<String> _escritos(WidgetTester tester) => [
  for (final campo in tester.widgetList<TextField>(find.byType(TextField)))
    campo.controller!.text,
];

void main() {
  prepararPruebasDeMaqueta();
  final es = leerArb('es');

  group('respuestas correctas', () {
    test('CA_042_01 CA_042_04 CA_042_07 CA_042_10 CA_042_14 CA_042_17 el '
        'repositorio llama las rutas con el cliente generado', () {
      final fuente = File(
        'lib/features/asistente/data/asistente_repository_api.dart',
      ).readAsStringSync();
      expect(fuente, contains('AsistenteApi'));
      expect(fuente, isNot(contains('enviarJson')));
      expect(fuente, isNot(contains("'asistente/")));
    });

    test('CA_042_07 borrador: cuerpo y solo los campos del contrato', () async {
      expect(
        _borrador.keys.toSet(),
        _delContrato('BorradorCotizacionResponse'),
      );
      final api = ApiFalsa((_) => jsonOk(_borrador));
      final b = await _repo(api).borrador('c-1');
      expect(api.llamadas, ['POST asistente/borrador-cotizacion']);
      expect(api.peticiones.single.json, {'conversacionId': 'c-1'});
      expect(api.peticiones.single.json.keys.toSet(), {
        ..._delContrato('ConversacionBody'),
      });
      expect(
        (b.precioSugerido, b.tiempoEstimado, b.dia, b.nota),
        (350, '1 hora', 'Lunes', 'Nota ficticia'),
      );
      expect((b.explicacion, b.deIa), ('Según la conversación', true));
    });

    test('CA_042_10 rango: consulta y solo los campos del contrato', () async {
      expect(_rango.keys.toSet(), _delContrato('RangoPrecioResponse'));
      final api = ApiFalsa((_) => jsonOk(_rango));
      final r = await _repo(api).rango('plomeria', 'fijo');
      expect(api.llamadas, ['GET asistente/rango-precio']);
      expect(api.peticiones.single.url.queryParameters, {
        'oficio': 'plomeria',
        'tipoTrabajo': 'fijo',
      });
      expect(
        (r!.minimo, r.maximo, r.muestras, r.fuente, r.copiaDel),
        (200, 400, 8, 'mercado', null),
      );
    });

    test(
      'CA_042_14 guardar bitácora: 200, cuerpo y campos del contrato',
      () async {
        expect(_bitacora.keys.toSet(), _delContrato('BitacoraResponse'));
        final api = ApiFalsa((_) => jsonOk(_bitacora));
        final b = await _repo(api).guardarBitacora(
          's 1/x',
          const Bitacora(
            sabe: ['Gotea'],
            porConfirmar: ['Medida'],
            queLlevar: ['Cinta'],
          ),
        );
        expect(api.peticiones.single.metodo, 'PUT');
        expect(
          api.peticiones.single.url.toString(),
          '$urlApiPrueba/api/v1/asistente/bitacora/s%201%2Fx',
        );
        expect(
          api.peticiones.single.json.keys.toSet(),
          _delContrato('BitacoraBody'),
        );
        expect(b.sabe, ['Gotea']);
        expect(b.porConfirmar, ['Medida']);
        expect(b.queLlevar, ['Cinta']);
        expect(b.actualizadaEn, DateTime.utc(2026, 11, 26, 10));
      },
    );

    testWidgets('CA_042_07 CA_042_10 CA_042_14 las pantallas muestran el '
        'resultado', (tester) async {
      final api = ApiFalsa(
        (p) => jsonOk(switch (p.ruta) {
          'asistente/borrador-cotizacion' => _borrador,
          'asistente/rango-precio' => _rango,
          _ => _bitacora,
        }),
      );
      await _montar(tester, api, hijo: const BorradorReal('c-1'));
      expect(_escritos(tester), ['350', '1 hora', 'Lunes', 'Nota ficticia']);
      await _montar(tester, api, hijo: const RangoReal(_consulta));
      expect(find.text('De 200 a 400 MXN'), findsOneWidget);
      await _montar(tester, api, hijo: const BitacoraReal('s-1'));
      await _tocar(tester, es['asistenteGuardar']!);
      expect(find.text(es['asistenteGuardada']!), findsOneWidget);
      expect(_escritos(tester), ['Gotea', 'Medida', 'Cinta']);
    });
  });

  for (final idioma in ['es', 'en']) {
    final arb = leerArb(idioma);

    group('errores por código ($idioma)', () {
      for (final (caso, nombre, pantalla) in <(String, String, Widget)>[
        ('CA_042_06', 'resumen', const ResumenReal('c-1')),
        ('CA_042_09', 'borrador', const BorradorReal('c-1')),
      ]) {
        for (final (estado, codigo, clave) in [
          (403, 'forbidden', 'errorAccesoDenegado'),
          (403, 'not_a_technician', 'errorAccesoDenegado'),
          (429, 'ai_daily_limit_reached', 'asistenteLimite'),
          (429, 'otro_limite', 'errorDemasiadosIntentos'),
        ]) {
          testWidgets('$caso $nombre: $estado $codigo', (tester) async {
            final api = ApiFalsa((_) => _error(estado, codigo));
            await _montar(tester, api, hijo: pantalla, idioma: idioma);
            expect(find.text(arb[clave]!), findsOneWidget);
            expect(find.text(arb['asistenteReintentar']!), findsOneWidget);
            expect(find.textContaining(codigo), findsNothing);
          });
        }
      }

      testWidgets('CA_042_12 rango: 403', (tester) async {
        final api = ApiFalsa((_) => _error(403, 'not_a_technician'));
        await _montar(
          tester,
          api,
          hijo: const RangoReal(_consulta),
          idioma: idioma,
        );
        expect(find.text(arb['errorAccesoDenegado']!), findsOneWidget);
        expect(find.text(arb['asistenteReintentar']!), findsOneWidget);
        expect(find.textContaining('not_a_technician'), findsNothing);
      });

      testWidgets('CA_042_16 guardar con 403 conserva lo escrito', (
        tester,
      ) async {
        final api = ApiFalsa(
          (p) => p.metodo == 'GET'
              ? _error(404, 'log_not_found')
              : _error(403, 'forbidden'),
        );
        await _montar(
          tester,
          api,
          hijo: const BitacoraReal('s-1'),
          idioma: idioma,
        );
        for (final (i, texto) in ['Gotea', 'Medida', 'Cinta'].indexed) {
          await tester.enterText(find.byType(TextField).at(i), texto);
        }
        await _tocar(tester, arb['asistenteGuardar']!);
        expect(find.text(arb['errorAccesoDenegado']!), findsOneWidget);
        expect(find.text(arb['asistenteGuardada']!), findsNothing);
        expect(_escritos(tester), ['Gotea', 'Medida', 'Cinta']);
      });

      testWidgets('CA_042_19 leer la bitácora con 403', (tester) async {
        final api = ApiFalsa((_) => _error(403, 'not_a_technician'));
        await _montar(
          tester,
          api,
          hijo: const BitacoraReal('s-1'),
          idioma: idioma,
        );
        expect(find.text(arb['errorAccesoDenegado']!), findsOneWidget);
        expect(find.text(arb['asistenteReintentar']!), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
      });

      testWidgets('CA_042_19 404 log_not_found: aún no hay bitácora', (
        tester,
      ) async {
        final api = ApiFalsa((_) => _error(404, 'log_not_found'));
        await _montar(
          tester,
          api,
          hijo: const BitacoraReal('s-1'),
          idioma: idioma,
        );
        expect(find.text(arb['asistenteBitacoraVacia']!), findsOneWidget);
        expect(find.textContaining('log_not_found'), findsNothing);
      });
    });
  }

  group('estados', () {
    for (final (caso, pantalla, vacio, clave)
        in <(String, Widget, http.Response Function(), String)>[
          (
            'CA_042_21',
            const ResumenReal('c-1'),
            () => jsonOk({
              ..._resumen,
              'sabe': <String>[],
              'porConfirmar': <String>[],
              'queLlevar': <String>[],
            }),
            'asistenteResumenVacio',
          ),
          (
            'CA_042_23',
            const RangoReal(_consulta),
            () => _error(404),
            'asistenteRangoVacio',
          ),
          (
            'CA_042_25',
            const BitacoraReal('s-1'),
            () => _error(404, 'log_not_found'),
            'asistenteBitacoraVacia',
          ),
        ]) {
      testWidgets('$caso carga, falla, sin conexión y vacío con Reintentar', (
        tester,
      ) async {
        final pendiente = Completer<http.Response>();
        var respuesta = () => pendiente.future;
        final api = ApiFalsa((_) => respuesta());
        await _montar(tester, api, hijo: pantalla);
        expect(find.text(es['asistenteCargando']!), findsOneWidget);

        // Un 403 es una falla del servidor; sin respuesta, no hay conexión.
        pendiente.complete(_error(403));
        await asentarMaqueta(tester);
        expect(find.text(es['errorAccesoDenegado']!), findsOneWidget);

        respuesta = () => throw http.ClientException('sin red');
        await _tocar(tester, es['asistenteReintentar']!);
        expect(find.text(es['errorSinConexion']!), findsOneWidget);

        respuesta = () async => vacio();
        await _tocar(tester, es['asistenteReintentar']!);
        expect(find.text(es[clave]!), findsOneWidget);

        final antes = api.peticiones.length;
        await _tocar(tester, es['asistenteReintentar']!);
        expect(api.peticiones, hasLength(antes + 1));
        expect(find.text(es[clave]!), findsOneWidget);
      });
    }

    testWidgets('CA_042_25 con texto escrito no se ofrece recargar', (
      tester,
    ) async {
      final api = ApiFalsa((_) => _error(404, 'log_not_found'));
      await _montar(tester, api, hijo: const BitacoraReal('s-1'));
      await tester.enterText(find.byType(TextField).last, 'Cinta');
      await tester.pump();
      expect(find.text(es['asistenteReintentar']!), findsNothing);
      await tester.enterText(find.byType(TextField).last, '');
      await tester.pump();
      expect(find.text(es['asistenteReintentar']!), findsOneWidget);
    });

    testWidgets('CA_042_25 una bitácora guardada se muestra al abrir', (
      tester,
    ) async {
      final api = ApiFalsa((_) => jsonOk(_bitacora));
      await _montar(tester, api, hijo: const BitacoraReal('s-1'));
      expect(_escritos(tester), ['Gotea', 'Medida', 'Cinta']);
      expect(find.text(es['asistenteBitacoraVacia']!), findsNothing);
    });
  });

  final pantallas = <(String, String?, Widget?)>[
    (
      'asistente',
      null,
      const SizedBox(height: 600, child: AsistenteChatReal()),
    ),
    ('resumen', 'tecnico/asistente/resumen/c-1', null),
    ('borrador', 'tecnico/asistente/borrador/c-1', null),
    ('rango', 'tecnico/asistente/rango/plomeria/fijo', null),
    ('bitácora', 'tecnico/asistente/bitacora/s-1', null),
  ];

  ApiFalsa apiConDatos() => ApiFalsa(
    (p) => jsonOk(switch (p.ruta.split('/')[1]) {
      'conversaciones' => _turno,
      'resumen-chat' => _resumen,
      'borrador-cotizacion' => _borrador,
      'rango-precio' => _rango,
      _ => _bitacora,
    }),
  );

  /// El asistente (ASI-01) trae su propia página: se monta sin envoltorio.
  Future<void> abrir(
    WidgetTester tester,
    ApiFalsa api,
    String nombre,
    String? ruta, {
    String idioma = 'es',
  }) async {
    await _montar(
      tester,
      api,
      ruta: ruta,
      hijo: ruta == null
          ? const SizedBox(height: 600, child: AsistenteChatReal(texto: 'Fuga'))
          : null,
      idioma: idioma,
    );
    if (nombre == 'asistente') {
      await _tocar(tester, leerArb(idioma)['asistenteEnviar']!);
    }
  }

  group('idiomas', () {
    // Lo que no es texto de la interfaz: datos ficticios del servidor, lo
    // escrito por la persona y el contador de caracteres.
    final datos = {
      'Fuga',
      'Gotea',
      'Medida',
      'Cinta',
      '350',
      '1 hora',
      'Lunes',
      'Nota ficticia',
      'Según la conversación',
      'Respuesta ficticia',
      'Cierra la llave',
      '• Gotea',
      '• Medida',
      '• Cinta',
    };
    for (final idioma in ['es', 'en']) {
      for (final (nombre, ruta, _) in pantallas) {
        testWidgets('CA_042_26 $nombre en $idioma sale del ARB', (
          tester,
        ) async {
          fijarPantalla(tester, tamano: tamanoMovil);
          await abrir(tester, apiConDatos(), nombre, ruta, idioma: idioma);
          final t = lookupAppLocalizations(Locale(idioma));
          final permitidos = {
            ...leerArb(idioma).values,
            t.asistenteRango('200', '400'),
            t.asistenteMuestras('8', 'mercado'),
            ...datos,
          };
          final visibles = [
            for (final x in tester.widgetList<Text>(find.byType(Text)))
              x.data ?? x.textSpan!.toPlainText(),
          ];
          expect(visibles, isNotEmpty);
          expect([
            for (final texto in visibles)
              if (!permitidos.contains(texto) &&
                  !RegExp(r'^\d+/\d+$').hasMatch(texto))
                texto,
          ], isEmpty);
        });
      }
    }
  });

  group('accesibilidad', () {
    for (final (nombre, ruta, _) in pantallas) {
      for (final conError in [false, true]) {
        testWidgets(
          'CA_042_27 $nombre ${conError ? 'con error' : 'con datos'}: 48 dp, '
          'semántica y texto al 200 %',
          (tester) async {
            // Primero el teléfono angosto (sin desbordes) y después una
            // pantalla alta, para medir también lo que queda debajo.
            fijarPantalla(tester, escalaDeTexto: 2);
            final semantica = tester.ensureSemantics();
            await abrir(
              tester,
              conError ? ApiFalsa((_) => _error(403)) : apiConDatos(),
              nombre,
              ruta,
            );
            expect(tester.takeException(), isNull);
            fijarPantalla(
              tester,
              tamano: const Size(320, 3000),
              escalaDeTexto: 2,
            );
            await asentarMaqueta(tester);
            expect(tester.takeException(), isNull);
            await expectAccesible(tester);
            semantica.dispose();
          },
        );
      }
    }
  });
}
