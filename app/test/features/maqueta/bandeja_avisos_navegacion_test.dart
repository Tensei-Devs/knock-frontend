// Spec 034 CA-E03 con la forma del router de la app: «Avisos» va encima de las
// pestañas y la visita y Trabajo viven dentro de ellas. Solo datos ficticios.
import 'package:app/core/router/rutas.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_bandeja.dart';
import '../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  for (final (rol, ruta, texto) in [
    ('cliente', Rutas.visita('v-9'), 'LA-VISITA'),
    ('tecnico', Rutas.trabajo, 'TRABAJO'),
  ]) {
    testWidgets('CA_034_E03 desde «Avisos» sobre las pestañas, el aviso de '
        'visita abre su pantalla como $rol sin romper la navegación', (
      tester,
    ) async {
      final router = await montarBandejaSobrePestanas(
        tester,
        'visitas',
        extra: {
          'comoRol': rol,
          'destino': {'pantalla': 'visita', 'id': 'v-9'},
        },
      );

      await tester.tap(find.text('Aviso de prueba'));
      await asentarMaqueta(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(texto), findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, ruta);

      router.go(Rutas.inicio);
      await asentarMaqueta(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('INICIO'), findsOneWidget);
    });
  }
}
