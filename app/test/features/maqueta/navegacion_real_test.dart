// KNOCK-288 (spec 045, REAL-06 / CA-E06): sin sesión y con API el asistente
// pide entrar y regresa a él, y Mi cuenta muestra la versión del paquete.
// Solo datos ficticios.
import 'dart:io';

import 'package:app/core/config/version_de_la_app.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/destino_de_regreso_provider.dart';
import 'package:app/core/router/rutas.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_E06 sin sesión y con API, el asistente lleva a entrar '
      'con regreso y no responde con reglas', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final c = await montarApp(
      tester,
      esTecnico: false,
      sesionIniciada: false,
      abrirEnEntrada: false,
      maqueta: true,
      extra: [urlApiProvider.overrideWithValue(urlApiPrueba)],
    );
    c.read(appRouterProvider).go('/m/asistente');
    await asentarMaqueta(tester);

    expect(ubicacion(c), Rutas.entrar);
    expect(c.read(destinoDeRegresoProvider), '/m/asistente');
    expect(find.text('Asistente Knock'), findsNothing);
  });

  test('CA_045_E06 la versión por omisión es la del pubspec', () {
    final linea = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final nombre = linea.substring('version:'.length).trim().split('+').first;
    expect(versionDelPubspec, nombre);
    expect(versionDeLaApp, isNotEmpty);
  });
}
