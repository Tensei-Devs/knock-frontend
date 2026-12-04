// KNOCK-288: el aviso con la app abierta tiene el aspecto del `.toast` de la
// maqueta (campana y título en negritas) sin colores fijos ni flotar
// (CA-024-17 y R-05 lo comprueban aparte).
import 'package:app/core/widgets/aviso_en_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('KNOCK-288 el aviso lleva la campana y el título en negritas', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                avisoEnApp(
                  titulo: 'Título de prueba',
                  cuerpo: 'Cuerpo de prueba',
                  accion: 'Ver',
                  alVer: () {},
                ),
              ),
              child: const Text('mostrar'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mostrar'));
    await tester.pumpAndSettle();

    final barra = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(barra.behavior, isNot(SnackBarBehavior.floating));
    expect(barra.backgroundColor, isNull, reason: 'el color es del tema');
    final campana = tester.widget<Icon>(
      find.byIcon(Icons.notifications_none_rounded),
    );
    final texto = DefaultTextStyle.of(
      tester.element(find.text('Cuerpo de prueba')),
    ).style.color;
    expect(campana.color, texto);
    final titulo = tester.widget<Text>(find.text('Título de prueba'));
    expect(titulo.style?.fontWeight, FontWeight.w800);
  });
}
