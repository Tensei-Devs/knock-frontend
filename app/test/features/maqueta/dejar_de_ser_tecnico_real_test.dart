// Spec 036 (enmienda 2026-12-01): «Dejar de ser técnico» con la API. Solo
// datos ficticios.
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/maqueta/dejar_de_ser_tecnico_real.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter/material.dart' show InkWell, SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/mi_perfil_json.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/montar_pantalla_con_api.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

Future<ProviderContainer> _montar(
  WidgetTester tester,
  ApiFalsa api, {
  VoidCallback? alTerminar,
}) async {
  final c = await montarPantallaConApi(
    tester,
    api,
    DejarDeSerTecnicoReal(alTerminar: alTerminar),
  );
  c.read(esTecnicoProvider.notifier).cambiar(esTecnico: true);
  return c;
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_036_E02 sin escribir ELIMINAR el botón queda deshabilitado', (
    tester,
  ) async {
    final api = ApiFalsa();
    await _montar(tester, api);

    await escribirEnCampo(tester, 0, 'eliminar');
    await tocarElTexto(tester, 'Dejar de ser técnico');

    expect(api.peticiones, isEmpty);
  });

  testWidgets('CA_036_E01 al confirmar llama DELETE /tecnicos/me y la cuenta '
      'queda de cliente con la sesión abierta', (tester) async {
    final api = ApiFalsa((_) => http.Response('', 204));
    var cerrada = false;
    final c = await _montar(tester, api, alTerminar: () => cerrada = true);
    final avisos = <String>[];
    final escucha = maq.avisos.stream.listen((a) => avisos.add(a.msg));
    addTearDown(escucha.cancel);
    expect(c.read(esTecnicoProvider), isTrue);

    await escribirEnCampo(tester, 0, 'ELIMINAR');
    await tocarElTexto(tester, 'Dejar de ser técnico');

    final pedida = api.peticiones.singleWhere((p) => p.metodo == 'DELETE');
    expect(pedida.ruta, 'tecnicos/me');
    expect(pedida.json, {'confirmacion': 'ELIMINAR'});
    expect(c.read(esTecnicoProvider), isFalse);
    expect(c.read(sesionIniciadaProvider), isTrue);
    expect(cerrada, isTrue);
    expect(avisos, [
      'Dejaste de ser técnico. Sigues con tu cuenta de cliente.',
    ]);
  });

  testWidgets('CA_036_E03 un 409 se explica y no cambia nada', (tester) async {
    final api = ApiFalsa(
      (_) => jsonOk({'code': 'deletion_not_allowed'}, estado: 409),
    );
    var cerrada = false;
    final c = await _montar(tester, api, alTerminar: () => cerrada = true);

    await escribirEnCampo(tester, 0, 'ELIMINAR');
    await tocarElTexto(tester, 'Dejar de ser técnico');

    expect(find.textContaining('visita en curso'), findsOneWidget);
    expect(c.read(esTecnicoProvider), isTrue);
    expect(cerrada, isFalse);
  });

  testWidgets('CA_036_E04 un 404 (ya era cliente) deja la vista de cliente', (
    tester,
  ) async {
    final api = ApiFalsa(
      (_) => jsonOk({'code': 'not_a_technician'}, estado: 404),
    );
    final c = await _montar(tester, api);

    await escribirEnCampo(tester, 0, 'ELIMINAR');
    await tocarElTexto(tester, 'Dejar de ser técnico');

    expect(c.read(esTecnicoProvider), isFalse);
  });

  testWidgets('CA_036_E01 Mi cuenta ofrece la acción en Mi negocio y, al '
      'confirmar, la cuenta queda de cliente', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final api = ApiFalsa((p) {
      if (p.metodo == 'DELETE') return http.Response('', 204);
      if (p.ruta == 'tecnicos/me') return jsonOk(miPerfilJson());
      return p.ruta == 'me' ? jsonOk(perfilJson()) : http.Response('', 404);
    });
    final c = await montarApp(
      tester,
      esTecnico: true,
      maqueta: true,
      extra: [
        urlApiProvider.overrideWithValue(urlApiPrueba),
        transporteHttpProvider.overrideWithValue(api.transporte),
        tokensInicialesProvider.overrideWithValue(tokensA),
      ],
    );
    c.read(appRouterProvider).go(Rutas.cuenta);
    await asentarMaqueta(tester);
    expect(find.text('Mi negocio', skipOffstage: false), findsOneWidget);

    await tocarElTexto(tester, 'Dejar de ser técnico');
    await escribirEnCampo(tester, 0, 'ELIMINAR');
    await tester.tap(find.widgetWithText(InkWell, 'Dejar de ser técnico').last);
    await asentarMaqueta(tester);

    expect(api.peticiones.where((p) => p.metodo == 'DELETE'), hasLength(1));
    expect(c.read(esTecnicoProvider), isFalse);
    expect(find.text('Mi negocio', skipOffstage: false), findsNothing);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
