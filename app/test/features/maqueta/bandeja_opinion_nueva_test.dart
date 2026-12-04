// KNOCK-288 (spec 034, AVI-A1, AVI-A2 y CA-E01 y CA-E02): el aviso
// `opinion_nueva` sale con el icono de opiniones y abre la reputación del
// técnico; un tipo desconocido no tiene destino. Solo datos ficticios.
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_bandeja.dart';
import '../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_034_E01 opinion_nueva sale con el icono de opiniones y al '
      'tocarlo queda leído y abre la reputación', (tester) async {
    final api = await montarBandeja(
      tester,
      'visitas',
      extra: {
        'destino': {'pantalla': 'opinion', 'id': 'o-1'},
      },
    );
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsOneWidget);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('REPUTACION'), findsOneWidget);
  });

  testWidgets('CA_034_E02 un tipo desconocido se muestra con su texto y sin '
      'destino', (tester) async {
    final api = await montarBandeja(tester, 'un_tipo_nuevo');
    expect(find.text('Texto que manda el servidor'), findsOneWidget);
    expect(find.byIcon(Icons.star_border), findsNothing);

    await tester.tap(find.text('Aviso de prueba'));
    await asentarMaqueta(tester);

    expect(api.llamadas, contains('POST avisos/a1/leido'));
    expect(find.text('REPUTACION'), findsNothing);
  });
}
