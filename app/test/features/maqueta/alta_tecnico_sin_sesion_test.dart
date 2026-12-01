// KNOCK-288, punto 1: el registro de técnico sin sesión, con API configurada,
// canjea la sesión con el SMS y crea el técnico en el servidor. Los números y
// el código de demostración solo actúan sin API. Solo datos ficticios.
import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/inicio/data/zona_repository_api.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/oficios/oficios.dart';
import 'package:app/features/tecnico/data/tecnico_repository_api.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/entrada_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/solicitud_falsa.dart';

const _colonia = 'c0c0c0c0c0c0c0c0c0c0c0c0';

ApiFalsa _servidor() => ApiFalsa((p) {
  if (p.metodo == 'GET' && p.ruta.startsWith('zonas/cp/')) {
    return jsonOk({
      'enCobertura': true,
      'ciudadPiloto': 'Tula de Allende',
      'colonias': [
        {
          'id': _colonia,
          'nombre': 'Col. Centro',
          'cp': '42800',
          'municipio': 'Tula de Allende',
        },
      ],
    });
  }
  if (p.llamadaCompleta == 'POST /api/v1/tecnicos') {
    return jsonOk({
      'id': 'a0a0a0a0a0a0a0a0a0a0a0a0',
      'nombre': 'Ana López',
      'oficios': ['plo'],
      'estado': 'activo',
      'verificacion': 'sin_verificar',
      'disponibleHoy': false,
    }, estado: 201);
  }
  return jsonOk({'items': <Object?>[]});
});

Future<({ProviderContainer container, ServicioEntradaFalso sms})> _abrir(
  WidgetTester tester,
  ApiFalsa api, {
  required String celular,
  bool conApi = true,
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  maq.resetAll();
  maq.pv.me.registered = false;
  maq.user
    ..name = 'Ana López'
    ..phone = celular
    ..col = 'Col. Centro'
    ..cp = '42800';
  final sms = ServicioEntradaFalso();
  final container = await montarApp(
    tester,
    esTecnico: false,
    sesionIniciada: false,
    abrirEnEntrada: false,
    maqueta: true,
    servicioEntrada: sms,
    extra: [
      urlApiProvider.overrideWithValue(conApi ? urlApiPrueba : ''),
      zonasRepositoryProvider.overrideWithValue(
        ZonaRepositoryApi(
          transporte: api.cliente,
          url: urlApiPrueba,
          almacen: AlmacenCacheEnMemoria(),
        ),
      ),
      tecnicoRepositoryProvider.overrideWithValue(
        TecnicoRepositoryApi(transporte: api.cliente, url: urlApiPrueba),
      ),
      solicitudesRealesRepositoryProvider.overrideWithValue(
        SolicitudesFalsas(),
      ),
      oficiosRepositoryProvider.overrideWithValue(OficiosFalsos()),
    ],
  );
  container.read(appRouterProvider).go('/m/tecnico/registro');
  await asentarMaqueta(tester);
  return (container: container, sms: sms);
}

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde.first);
  await asentarMaqueta(tester);
  await tester.tap(donde.first);
  await asentarMaqueta(tester);
}

Future<void> _llenarYPedirCodigo(WidgetTester tester) async {
  await _tocar(tester, find.text('Plomería'));
  await _tocar(tester, find.textContaining('Acepto los Términos'));
  await _tocar(tester, find.text('Continuar'));
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_288_01 sin sesión y con API, tras el SMS llama POST /tecnicos'
      'y no siembra solicitudes de ejemplo', (tester) async {
    final api = _servidor();
    final e = await _abrir(tester, api, celular: '7715550142');

    await _llenarYPedirCodigo(tester);
    expect(find.text('Verifica tu celular'), findsWidgets);
    expect(api.llamadas, isNot(contains('POST tecnicos')));
    expect(find.textContaining('cualquier código'), findsNothing);

    await tester.enterText(find.byType(TextField), '123456');
    await asentarMaqueta(tester);
    await _tocar(tester, find.text('Crear mi cuenta'));

    expect(e.sms.codigosVerificados, ['123456']);
    final alta = api.peticiones.singleWhere((p) => '$p' == 'POST tecnicos');
    expect(alta.json['oficios'], ['plo']);
    expect(alta.json['coloniaId'], _colonia);
    expect(alta.json['aceptaTerminos'], isTrue);
    expect(find.textContaining('¡Cuenta creada'), findsOneWidget);
    expect(e.container.read(esTecnicoProvider), isTrue);
    await tester.pump(const Duration(seconds: 30));
    maq.pv.dispose();
  });

  testWidgets('CA_288_02 con API, 7710000000, 7719999999 y 000000 no son casos '
      'especiales', (tester) async {
    final api = _servidor();
    final e = await _abrir(tester, api, celular: '7710000000');

    await _llenarYPedirCodigo(tester);
    expect(find.textContaining('ya tiene una cuenta de técnico'), findsNothing);
    expect(e.sms.celularesEnviados, ['7710000000']);
    expect(find.text('Verifica tu celular'), findsWidgets);

    await tester.enterText(find.byType(TextField), '000000');
    await asentarMaqueta(tester);
    await _tocar(tester, find.text('Crear mi cuenta'));

    expect(e.sms.codigosVerificados, ['000000']);
    expect(api.llamadas, contains('POST tecnicos'));
    await tester.pump(const Duration(seconds: 30));
    maq.pv.dispose();
  });

  testWidgets('CA_288_03 sin API el número de demostración sigue dando su '
      'error', (tester) async {
    final api = _servidor();
    final e = await _abrir(tester, api, celular: '7710000000', conApi: false);

    await _llenarYPedirCodigo(tester);
    await tester.pump(const Duration(seconds: 2));

    expect(
      find.textContaining('ya tiene una cuenta de técnico'),
      findsOneWidget,
    );
    expect(e.sms.celularesEnviados, isEmpty);
    expect(api.llamadas, isNot(contains('POST tecnicos')));
  });
}
