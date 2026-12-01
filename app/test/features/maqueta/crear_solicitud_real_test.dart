// KNOCK-288: con sesión, API y la subida de fotos encendida, «Enviar
// solicitud» sube de 1 a 5 fotos (backend 062) y crea la solicitud
// (`POST /solicitudes`, spec 015 y backend 020). Sin API, o con la subida
// apagada, sigue el flujo de datos de ejemplo. Spec 051: la sugerencia de
// oficio con la foto, en el paso «Qué pasa».
import 'dart:async';
import 'dart:typed_data';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/config/sugerencia_oficio.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/data/foto_preparada.dart';
import 'package:app/features/actividad/data/solicitud_repository_api.dart';
import 'package:app/features/actividad/data/subida_de_fotos_api.dart';
import 'package:app/features/actividad/data/sugerencia_oficio_api.dart';
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/features/direcciones/data/direcciones_repository_api.dart';
import 'package:app/features/direcciones/direcciones_providers.dart';
import 'package:app/features/inicio/data/zona_repository_api.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/oficios/oficios.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/solicitud_falsa.dart';

const _coloniaId = 'c0c0c0c0c0c0c0c0c0c0c0c0';
const _solicitudId = 'b0b0b0b0b0b0b0b0b0b0b0b0';

Map<String, Object?> _zona() => {
  'enCobertura': true,
  'ciudadPiloto': 'Tula de Allende',
  'colonias': [
    {
      'id': 'a0a0a0a0a0a0a0a0a0a0a0a0',
      'nombre': 'Col. Otra',
      'cp': '42800',
      'municipio': 'Tula de Allende',
    },
    {
      'id': _coloniaId,
      'nombre': 'Col. Centro',
      'cp': '42800',
      'municipio': 'Tula de Allende',
    },
  ],
};

Map<String, Object?> _creada() => {
  'id': _solicitudId,
  'estado': 'enviada',
  'modalidad': 'domicilio',
  'oficio': {'clave': 'plo', 'nombre': 'Plomería'},
  'colonia': {'id': _coloniaId, 'nombre': 'Col. Centro', 'cp': '42800'},
  'descripcion': 'Gotea la llave del baño',
  'fotos': <Object?>[],
  'dia': '2026-11-20',
  'franja': 'manana',
  'direccion': 'Calle Jacarandas 45',
  'totalCotizaciones': 0,
  'venceEn': '2026-11-22T18:00:00Z',
  'creadoEn': '2026-11-20T18:00:00Z',
};

Map<String, Object?> _fila() => {
  'id': _solicitudId,
  'estado': 'enviada',
  'oficioNombre': 'Plomería',
  'coloniaNombre': 'Col. Centro',
  'dia': '2026-11-20',
  'franja': 'manana',
  'totalFotos': 0,
  'totalCotizaciones': 0,
  'venceEn': '2026-11-22T18:00:00Z',
  'creadoEn': '2026-11-20T18:00:00Z',
};

String _idDeFoto(int n) => '$n'.padLeft(32, '0');

/// Servidor falso: la zona, la subida de fotos, la creación y la lista.
ApiFalsa _servidor({
  FutureOr<http.Response> Function()? alCrear,
  http.Response? Function(String id)? alConfirmar,
  String coloniaGuardada = 'Col. Centro',
}) {
  var creada = false;
  var enlaces = 0;
  return ApiFalsa((p) async {
    final ruta = p.llamadaCompleta;
    if (ruta == 'POST /api/v1/imagenes/subidas') {
      final id = _idDeFoto(++enlaces);
      return jsonOk({
        'id': id,
        'urlSubida': 'https://almacen.knock.test/$id',
        'metodo': 'PUT',
        'encabezados': <String, String>{},
      }, estado: 201);
    }
    if (ruta.endsWith('/confirmar')) {
      final id = p.url.pathSegments[p.url.pathSegments.length - 2];
      return alConfirmar?.call(id) ?? jsonOk({'id': id});
    }
    if (ruta.startsWith('GET /api/v1/zonas/cp/')) return jsonOk(_zona());
    if (ruta == 'GET /api/v1/me/direcciones') {
      return jsonOk([
        {
          'id': 'dir-1',
          'calleNumero': 'Calle Jacarandas 45',
          'colonia': coloniaGuardada,
          'referencias': null,
          'principal': true,
          'creadoEn': '2026-11-20T18:00:00Z',
        },
      ]);
    }
    if (ruta == 'POST /api/v1/solicitudes') {
      final r = await (alCrear?.call() ?? jsonOk(_creada(), estado: 201));
      if (r.statusCode == 201) creada = true;
      return r;
    }
    if (ruta == 'GET /api/v1/solicitudes') {
      return jsonOk({
        'items': creada ? [_fila()] : <Object?>[],
        'nextCursor': null,
      });
    }
    return http.Response('', 404);
  });
}

http.Response _problema(int estado, String codigo) => jsonOk({
  'type': 'about:blank',
  'title': 'x',
  'status': estado,
  'code': codigo,
}, estado: estado);

Future<void> _abrir(
  WidgetTester tester,
  ApiFalsa api, {
  bool conApi = true,
  bool conFotos = true,
  List<String> fotos = const ['/privado/foto1.jpg'],
  int paso = 3,
  bool sugerencia = false,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  maq.resetAll();
  maq.user
    ..col = 'Col. Centro'
    ..cp = '42800'
    ..addr = 'Calle Jacarandas 45';
  maq.startReq(
    cat: 'plo',
    desc: 'Gotea la llave del baño',
    photos: [...fotos],
    step: paso,
  );
  final container = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    extra: [
      solicitudesRealesRepositoryProvider.overrideWithValue(
        SolicitudRepositoryApi(
          transporte: api.cliente,
          url: urlApiPrueba,
          fotos: SubidaDeFotosApi(
            transporte: api.cliente,
            url: urlApiPrueba,
            almacenamiento: ApiFalsa((_) => http.Response('', 201)).cliente,
            leer: (_) async => Uint8List.fromList([1]),
            preparar: (bytes) async => FotoLista(
              bytes: bytes,
              tipoContenido: 'image/jpeg',
              ancho: 1,
              alto: 1,
            ),
          ),
        ),
      ),
      subidaDeFotosActivaProvider.overrideWithValue(conFotos),
      direccionesRepositoryProvider.overrideWithValue(
        DireccionesRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
      ),
      zonasRepositoryProvider.overrideWithValue(
        ZonaRepositoryApi(
          transporte: api.cliente,
          url: urlApiPrueba,
          almacen: AlmacenCacheEnMemoria(),
        ),
      ),
      solicitudesRealesActivasProvider.overrideWithValue(conApi),
      oficiosRepositoryProvider.overrideWithValue(OficiosFalsos()),
      intervaloRefrescoSolicitudProvider.overrideWithValue(null),
      sugerenciaOficioActivaProvider.overrideWithValue(sugerencia),
      sugerenciaOficioRepositoryProvider.overrideWithValue(
        SugerenciaOficioApi(transporte: api.cliente, url: urlApiPrueba),
      ),
    ],
  );
  container.read(appRouterProvider).go('/m/solicitar');
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta(
    alTerminar: () => provs.removeWhere((k, _) => k.startsWith('api:')),
  );

  testWidgets('CA_288_01 sube la foto, envía POST /solicitudes con su '
      'archivoId y sin Idempotency-Key, y refresca la lista', (tester) async {
    final api = _servidor();
    await _abrir(tester, api);
    api.peticiones.clear();

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.llamadas.where((l) => l.startsWith('POST')), [
      'POST imagenes/subidas',
      'POST imagenes/subidas/${_idDeFoto(1)}/confirmar',
      'POST solicitudes',
    ]);
    final posts = api.peticiones.where((p) => '$p' == 'POST solicitudes');
    final cuerpo = posts.single.json;
    expect(cuerpo['oficioClave'], 'plo');
    expect(cuerpo['coloniaId'], _coloniaId);
    expect(cuerpo['descripcion'], 'Gotea la llave del baño');
    expect(cuerpo['fotos'], [_idDeFoto(1)]);
    expect(cuerpo['franja'], 'manana');
    expect(cuerpo['direccion'], 'Calle Jacarandas 45');
    expect(cuerpo.containsKey('modalidad'), isFalse);
    expect(posts.single.cabeceras.containsKey('idempotency-key'), isFalse);
    expect(
      api.llamadas.where((l) => l == 'GET solicitudes'),
      isNotEmpty,
      reason: 'tras crear se vuelve a pedir la lista',
    );
    expect(find.textContaining('Tu solicitud va en camino'), findsOneWidget);
    expect(maq.job(_solicitudId)?.real, isTrue);
    expect(maq.req, isNull);
  });

  testWidgets('CA_288_02 error del servidor: muestra el mensaje, no avanza '
      'y deja reintentar', (tester) async {
    final api = _servidor(alCrear: () => _problema(422, 'content_rejected'));
    await _abrir(tester, api);

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(
      find.textContaining('Tu descripción no se pudo publicar'),
      findsOneWidget,
    );
    expect(find.textContaining('Tu solicitud va en camino'), findsNothing);
    expect(maq.req, isNotNull, reason: 'el borrador sigue intacto');
    expect(maq.jobs.where((j) => j.real), isEmpty);
    // El botón vuelve a estar disponible.
    expect(find.text('Enviar solicitud'), findsOneWidget);
  });

  testWidgets('CA_288_03 sin red: mensaje de conexión y no avanza', (
    tester,
  ) async {
    final api = _servidor(alCrear: () => throw http.ClientException('sin red'));
    await _abrir(tester, api);

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(
      find.textContaining('No pudimos conectar con Knock'),
      findsOneWidget,
    );
    expect(find.textContaining('Tu solicitud va en camino'), findsNothing);
    expect(maq.jobs.where((j) => j.real), isEmpty);
  });

  testWidgets('CA_288_04 el doble toque no duplica la solicitud', (
    tester,
  ) async {
    final espera = Completer<void>();
    final api = _servidor(
      alCrear: () async {
        await espera.future;
        return jsonOk(_creada(), estado: 201);
      },
    );
    await _abrir(tester, api);

    await tester.tap(find.text('Enviar solicitud'));
    await tester.pump();
    expect(find.text('Enviando…'), findsOneWidget);
    await tester.tap(find.text('Enviando…'), warnIfMissed: false);
    await tester.pump();
    espera.complete();
    await asentarMaqueta(tester);

    expect(api.llamadas.where((l) => l == 'POST solicitudes'), hasLength(1));
    expect(
      api.llamadas.where((l) => l == 'POST imagenes/subidas'),
      hasLength(1),
    );
    expect(find.textContaining('Tu solicitud va en camino'), findsOneWidget);
  });

  testWidgets('CA_288_05 una colonia que el servidor no conoce no envía '
      'nada', (tester) async {
    final api = _servidor(coloniaGuardada: 'Col. Inventada');
    await _abrir(tester, api);

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.peticiones.where((p) => p.metodo == 'POST'), isEmpty);
    expect(find.textContaining('ya no están disponibles'), findsOneWidget);
  });

  testWidgets('CA_288_06 sin API sigue el flujo de datos de ejemplo', (
    tester,
  ) async {
    final api = _servidor();
    await _abrir(tester, api, conApi: false);

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.peticiones, isEmpty);
    expect(find.textContaining('Tu solicitud va en camino'), findsOneWidget);
    expect(maq.jobs.first.real, isFalse);
    // Deja correr los temporizadores de las cotizaciones de ejemplo.
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('CA_288_07 con la subida de fotos apagada no llama a la API y '
      'sigue el flujo de ejemplo', (tester) async {
    final api = _servidor();
    await _abrir(tester, api, conFotos: false);
    api.peticiones.clear();

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.peticiones.where((p) => p.metodo != 'GET'), isEmpty);
    expect(maq.jobs.first.real, isFalse);
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('CA_288_08 envía las cinco fotos en orden', (tester) async {
    final api = _servidor();
    await _abrir(
      tester,
      api,
      fotos: [for (var i = 1; i <= 5; i++) '/privado/foto$i.jpg'],
    );

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    final creada = api.peticiones.singleWhere(
      (p) => '$p' == 'POST solicitudes',
    );
    expect(creada.json['fotos'], [for (var i = 1; i <= 5; i++) _idDeFoto(i)]);
  });

  testWidgets('CA_288_09 sin fotos no sube ni crea nada', (tester) async {
    final api = _servidor();
    await _abrir(tester, api, fotos: const []);
    api.peticiones.clear();

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.peticiones.where((p) => p.metodo == 'POST'), isEmpty);
    expect(maq.jobs.where((j) => j.real), isEmpty);
  });

  testWidgets('CA_288_10 si una foto falla no crea la solicitud, y al '
      'reintentar no repite las que ya subieron', (tester) async {
    var fallar = true;
    final api = _servidor(
      alConfirmar: (id) => fallar && id == _idDeFoto(2)
          ? _problema(503, 'moderation_unavailable')
          : null,
    );
    await _abrir(
      tester,
      api,
      fotos: ['/privado/foto1.jpg', '/privado/foto2.jpg'],
    );

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);
    expect(api.llamadas, isNot(contains('POST solicitudes')));
    expect(maq.req, isNotNull);

    fallar = false;
    api.peticiones.clear();
    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(
      api.llamadas.where((l) => l == 'POST imagenes/subidas'),
      hasLength(1),
    );
    final creada = api.peticiones.singleWhere(
      (p) => '$p' == 'POST solicitudes',
    );
    expect(creada.json['fotos'], [_idDeFoto(1), _idDeFoto(3)]);
  });

  testWidgets('CA_288_11 si el servidor rechaza una foto al crear, el '
      'reintento las sube de nuevo', (tester) async {
    var rechazar = true;
    final api = _servidor(
      alCrear: () => rechazar
          ? _problema(422, 'photo_invalid')
          : jsonOk(_creada(), estado: 201),
    );
    await _abrir(tester, api);

    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);
    rechazar = false;
    api.peticiones.clear();
    await tester.tap(find.text('Enviar solicitud'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST imagenes/subidas'));
    final creada = api.peticiones.singleWhere(
      (p) => '$p' == 'POST solicitudes',
    );
    expect(creada.json['fotos'], [_idDeFoto(2)]);
  });

  group('spec 051, sugerir oficio con la foto', () {
    const ruta = 'POST asistente/sugerencia-oficio';
    const boton = 'Sugerir oficio con mi foto';
    const rotuloAzure =
        'Sugerencia automática a partir de tu foto, de un servicio de '
        'inteligencia artificial de Azure. Puede equivocarse; tú eliges.';
    const rotuloReglas =
        'Coincide con las palabras de tu descripción. No es un análisis de '
        'tu foto. Tú eliges.';
    const neutro =
        'No estamos seguros. Elige el oficio que mejor describa tu problema.';

    Map<String, Object?> respuesta({
      String estado = 'sugerido',
      String fuente = 'azure_vision',
      String? motivo,
      List<String> claves = const ['mec', 'plo'],
    }) => {
      'estado': estado,
      'fuente': fuente,
      'motivoRespaldo': motivo,
      'sugerencias': [
        for (final c in claves)
          {'oficioClave': c, 'nombre': cats[c]?.name ?? c, 'puntaje': 0.87},
      ],
    };

    ApiFalsa servidor(FutureOr<http.Response> Function() sugerir) {
      final base = _servidor();
      final responder = base.responder;
      base.responder = (p) => '$p' == ruta ? sugerir() : responder(p);
      return base;
    }

    Future<void> abrir(
      WidgetTester tester,
      ApiFalsa api, {
      bool encendida = true,
      List<String> fotos = const ['/privado/foto1.jpg'],
    }) async {
      await _abrir(tester, api, fotos: fotos, paso: 2, sugerencia: encendida);
      api.peticiones.clear();
    }

    Future<void> pedir(WidgetTester tester, {bool aceptar = true}) async {
      await tester.ensureVisible(find.text(boton));
      await tester.tap(find.text(boton));
      await asentarMaqueta(tester);
      await tester.tap(find.text(aceptar ? 'Enviar la foto' : 'No enviar'));
      await asentarMaqueta(tester);
    }

    testWidgets('CA_051_01 apagada, el paso es el de siempre y no sube ni '
        'llama a nada', (tester) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api, encendida: false);

      expect(find.text(boton), findsNothing);
      expect(api.peticiones, isEmpty);
    });

    testWidgets('CA_051_02 encendida y sin foto no aparece el botón', (
      tester,
    ) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api, fotos: const []);
      expect(find.text(boton), findsNothing);
    });

    testWidgets('CA_051_02 encendida y con foto aparece el botón, y nada sale '
        'mientras se escribe', (tester) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api);
      expect(find.text(boton), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Gotea la tina');
      await asentarMaqueta(tester);
      expect(api.peticiones, isEmpty);
    });

    testWidgets('CA_051_03 primero el aviso, y «No enviar» no sube ni llama '
        'a nada', (tester) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api);
      await tester.ensureVisible(find.text(boton));
      await tester.tap(find.text(boton));
      await asentarMaqueta(tester);

      expect(
        find.text('¿Enviar tu foto a un servicio de Azure?'),
        findsOneWidget,
      );
      expect(find.textContaining('fuera de México'), findsOneWidget);
      await tester.tap(find.text('No enviar'));
      await asentarMaqueta(tester);
      expect(api.peticiones, isEmpty);
    });

    testWidgets('CA_051_04 sube la foto una vez, pide una sugerencia y la '
        'solicitud reutiliza el mismo archivoId', (tester) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api);
      await pedir(tester);

      expect(api.llamadas.where((l) => l == ruta), hasLength(1));
      final pedido = api.peticiones.singleWhere((p) => '$p' == ruta).json;
      expect(pedido, {
        'archivoId': _idDeFoto(1),
        'consentimientoAnalisisFoto': true,
        'texto': 'Gotea la llave del baño',
      });

      await tester.ensureVisible(find.text('Siguiente'));
      await tester.tap(find.text('Siguiente'));
      await asentarMaqueta(tester);
      await tester.tap(find.text('Enviar solicitud'));
      await asentarMaqueta(tester);

      expect(
        api.llamadas.where((l) => l == 'POST imagenes/subidas'),
        hasLength(1),
        reason: 'la foto no se sube dos veces',
      );
      final creada = api.peticiones.singleWhere(
        (p) => '$p' == 'POST solicitudes',
      );
      expect(creada.json['fotos'], [_idDeFoto(1)]);
    });

    testWidgets('CA_051_05 de Azure: hasta 3 oficios en orden, con su rótulo '
        'y sin puntaje', (tester) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api);
      await pedir(tester);

      expect(find.text(rotuloAzure), findsOneWidget);
      final mec = tester.getTopLeft(find.text(cats['mec']!.name).last);
      final plo = tester.getTopLeft(find.text(cats['plo']!.name).last);
      expect(mec.dx < plo.dx || mec.dy < plo.dy, isTrue);
      expect(find.textContaining('%'), findsNothing);
      expect(find.textContaining('0.87'), findsNothing);
    });

    testWidgets('CA_051_06 por reglas: su rótulo, nunca el de la foto ni '
        '«automática»', (tester) async {
      final api = servidor(() => jsonOk(respuesta(fuente: 'sinonimos')));
      await abrir(tester, api);
      await pedir(tester);

      expect(find.text(rotuloReglas), findsOneWidget);
      expect(find.text(rotuloAzure), findsNothing);
      expect(find.textContaining('automática'), findsNothing);
      expect(find.textContaining('inteligencia artificial'), findsNothing);
    });

    for (final motivo in ['disabled', 'unavailable', 'limit', 'no_match']) {
      testWidgets('CA_051_07 sin sugerencia por $motivo: texto neutro, sin '
          'el motivo ni reintento', (tester) async {
        final api = servidor(
          () => jsonOk(
            respuesta(
              estado: 'sin_sugerencia',
              fuente: 'ninguna',
              motivo: motivo,
              claves: const [],
            ),
          ),
        );
        await abrir(tester, api);
        await pedir(tester);

        expect(find.text(neutro), findsOneWidget);
        expect(find.textContaining(motivo), findsNothing);
        expect(api.llamadas.where((l) => l == ruta), hasLength(1));
      });
    }

    testWidgets('CA_051_08 tocar un oficio lo elige; sin tocar, no cambia', (
      tester,
    ) async {
      final api = servidor(() => jsonOk(respuesta()));
      await abrir(tester, api);
      await pedir(tester);
      expect(maq.req!.cat, 'plo');

      await tester.tap(find.text(cats['mec']!.name).last);
      await asentarMaqueta(tester);
      expect(maq.req!.cat, 'mec');
      expect(api.llamadas.where((l) => l == 'POST solicitudes'), isEmpty);
    });

    testWidgets('CA_051_08 un oficio que el formulario no conoce no se '
        'ofrece', (tester) async {
      final api = servidor(
        () => jsonOk(respuesta(claves: const ['desconocido'])),
      );
      await abrir(tester, api);
      await pedir(tester);

      expect(find.text('desconocido'), findsNothing);
      expect(find.text(neutro), findsOneWidget);
    });

    for (final (caso, responder, texto) in [
      (
        '404',
        () => _problema(404, 'photo_not_found'),
        'No pudimos usar esa foto. Prueba con otra o elige el oficio.',
      ),
      (
        '422',
        () => _problema(422, 'validation_failed'),
        'No pudimos pedir la sugerencia. Revisa tu descripción y tu foto.',
      ),
      (
        '413',
        () => _problema(413, 'payload_too_large'),
        'No pudimos pedir la sugerencia. Revisa tu descripción y tu foto.',
      ),
      (
        'sin red',
        () => throw http.ClientException('sin red'),
        'La sugerencia no está disponible. Puedes elegir el oficio.',
      ),
    ]) {
      testWidgets('CA_051_09 con $caso conserva lo escrito y no reintenta', (
        tester,
      ) async {
        final api = servidor(responder);
        await abrir(tester, api);
        await pedir(tester);

        expect(find.text(texto), findsOneWidget);
        expect(find.text('Gotea la llave del baño'), findsWidgets);
        expect(maq.req!.photos, hasLength(1));
        expect(api.llamadas.where((l) => l == ruta), hasLength(1));
        expect(find.text('Siguiente'), findsOneWidget);
      });
    }
  });
}
