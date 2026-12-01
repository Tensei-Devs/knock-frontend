// Spec 017 (R-14): la lista de colonias con lector de pantalla y texto al 200 %.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/montar_paso_de_zona.dart';

Future<void> _controlesAccesibles(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('CA_017_11 cada colonia se anuncia con nombre y código postal, '
      'los controles miden 48 dp y al 200 % no se corta nada', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantica = tester.ensureSemantics();
    final p = PasoMontado();
    await p.montar(tester, escala: 2);
    await _controlesAccesibles(tester);

    await p.buscar(tester, '42800');
    for (final nombre in ['Centro', 'San Marcos']) {
      await tester.ensureVisible(find.text(nombre));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text(nombre)).label,
        allOf(contains(nombre), contains('C.P. 42800')),
      );
    }
    await _controlesAccesibles(tester);
    await tocar(tester, 'Centro');
    await _controlesAccesibles(tester);

    p.zonas.fueraDeCobertura();
    await tocar(tester, 'Cambiar');
    await tocar(tester, 'Cambiar');
    await p.buscar(tester, '99999');
    await _controlesAccesibles(tester);
    semantica.dispose();
  });
}
