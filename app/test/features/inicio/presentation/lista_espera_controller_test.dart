// Spec 017 (R-08, R-15): lista de espera sin coordenadas.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/montar_paso_de_zona.dart';

const _listo = '¡Listo! Te avisaremos cuando lleguemos a tu zona.';

Future<PasoMontado> _fuera(WidgetTester tester) async {
  final p = PasoMontado()..zonas.fueraDeCobertura();
  await p.montar(tester);
  await p.buscar(tester, '99999');
  return p;
}

Future<void> _municipio(WidgetTester tester, String texto) => tester.enterText(
  find.widgetWithText(TextField, 'Municipio (opcional)'),
  texto,
);

void main() {
  test('CA_017_05 el municipio admite letras, espacios, punto, guion y '
      'apóstrofo, de 1 a 100', () {
    for (final bueno in ['Tula', "San Juan d'Ávila", 'Sta. María-Ñ']) {
      expect(esMunicipioValido(bueno), isTrue, reason: bueno);
    }
    for (final malo in ['', ' ', 'Tula 2', 'a<b', 'a' * 101]) {
      expect(esMunicipioValido(malo), isFalse, reason: malo);
    }
  });

  testWidgets('CA_017_05 avisar manda el código postal y el municipio', (
    tester,
  ) async {
    final p = await _fuera(tester);
    await _municipio(tester, ' Actopan ');

    await tocar(tester, 'Avísame cuando lleguen');

    expect(p.listaEspera.registros.single, (cp: '99999', municipio: 'Actopan'));
    expect(find.text(_listo), findsOneWidget);
  });

  testWidgets('CA_017_05 sin municipio va solo el código postal', (
    tester,
  ) async {
    final p = await _fuera(tester);

    await tocar(tester, 'Avísame cuando lleguen');

    expect(p.listaEspera.registros.single, (cp: '99999', municipio: null));
  });

  testWidgets('CA_017_05 un municipio no válido no se manda', (tester) async {
    final p = await _fuera(tester);
    await _municipio(tester, 'Zona 4');

    await tocar(tester, 'Avísame cuando lleguen');

    expect(p.listaEspera.registros, isEmpty);
    expect(find.textContaining('Revisa el municipio'), findsOneWidget);
  });

  testWidgets('CA_017_14 si ya estaba lo dice y no ofrece repetir', (
    tester,
  ) async {
    final p = await _fuera(tester);
    p.listaEspera.yaRegistrado = true;

    await tocar(tester, 'Avísame cuando lleguen');

    expect(find.text('Ya estabas en la lista. Te avisaremos.'), findsOneWidget);
    expect(find.text('Avísame cuando lleguen'), findsNothing);
    expect(p.listaEspera.registros, hasLength(1));
  });

  testWidgets('CA_017_10 un fallo se explica y se puede volver a intentar', (
    tester,
  ) async {
    final p = await _fuera(tester);
    p.listaEspera.error = const ServicioNoDisponibleFailure();

    await tocar(tester, 'Avísame cuando lleguen');
    expect(
      find.text('Algo salió mal de nuestro lado. Intenta de nuevo.'),
      findsOneWidget,
    );
    p.listaEspera.error = null;
    await tocar(tester, 'Avísame cuando lleguen');

    expect(p.listaEspera.registros, hasLength(2));
    expect(find.text(_listo), findsOneWidget);
  });
}
