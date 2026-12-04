// Spec 045, CA-07 (R-07): las animaciones de la maqueta respetan «reducir
// movimiento» y, sin el ajuste, se animan.
import 'package:app/features/maqueta/anim_k.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _montar(
  WidgetTester tester,
  Widget hijo, {
  bool reducir = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducir),
        child: Scaffold(body: Center(child: hijo)),
      ),
    ),
  ),
);

double _opacidad(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('hola'),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

double _escalaDeLaInsignia(WidgetTester tester) => tester
    .widget<Transform>(
      find.ancestor(of: find.text('3'), matching: find.byType(Transform)).first,
    )
    .transform
    .getMaxScaleOnAxis();

void main() {
  setUp(() => ignorarEntornoDePruebas = true);
  tearDown(() => ignorarEntornoDePruebas = false);

  group('CA_045_07 Pulsa', () {
    testWidgets('CA_045_07 al tocar se encoge y al soltar vuelve', (
      tester,
    ) async {
      await _montar(tester, const Pulsa(child: Text('hola')));
      double escala() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
      final dedo = await tester.startGesture(
        tester.getCenter(find.text('hola')),
      );
      await tester.pump();
      expect(escala(), 0.97);
      await dedo.up();
      await tester.pumpAndSettle();
      expect(escala(), 1);
    });

    testWidgets('CA_045_07 con reducir movimiento no escala', (tester) async {
      await _montar(tester, const Pulsa(child: Text('hola')), reducir: true);
      expect(find.byType(AnimatedScale), findsNothing);
      expect(find.text('hola'), findsOneWidget);
    });
  });

  group('CA_045_07 Aparece', () {
    testWidgets('CA_045_07 aparece poco a poco, cada paso un poco después', (
      tester,
    ) async {
      await _montar(tester, const Aparece(i: 2, child: Text('hola')));
      expect(_opacidad(tester), 0);
      await tester.pump(const Duration(milliseconds: 90));
      await tester.pumpAndSettle();
      expect(_opacidad(tester), 1);
    });

    testWidgets('CA_045_07 con reducir movimiento ya está visible', (
      tester,
    ) async {
      await _montar(
        tester,
        const Aparece(i: 5, child: Text('hola')),
        reducir: true,
      );
      expect(_opacidad(tester), 1);
    });
  });

  group('CA_045_07 CargaInicial', () {
    Widget carga(String clave) => CargaInicial(
      clave: clave,
      esqueleto: const Text('esqueleto'),
      child: const Text('contenido'),
    );

    testWidgets('CA_045_07 muestra el esqueleto solo la primera vez', (
      tester,
    ) async {
      await _montar(tester, carga('anim-primera'));
      expect(find.text('esqueleto'), findsOneWidget);
      expect(find.text('contenido'), findsNothing);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('contenido'), findsOneWidget);
      expect(find.text('esqueleto'), findsNothing);

      await _montar(tester, const SizedBox());
      await _montar(tester, carga('anim-primera'));
      expect(find.text('contenido'), findsOneWidget);
      expect(find.text('esqueleto'), findsNothing);
    });

    testWidgets('CA_045_07 con reducir movimiento salta el esqueleto', (
      tester,
    ) async {
      await _montar(tester, carga('anim-reducido'), reducir: true);
      expect(find.text('contenido'), findsOneWidget);
      expect(find.text('esqueleto'), findsNothing);
    });
  });

  group('CA_045_07 PulsoInsignia', () {
    testWidgets('CA_045_07 pulsa cuando cambia el valor', (tester) async {
      await _montar(tester, const PulsoInsignia(valor: 1, child: Text('3')));
      await tester.pumpAndSettle();
      expect(_escalaDeLaInsignia(tester), 1);
      await _montar(tester, const PulsoInsignia(valor: 2, child: Text('3')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 180));
      expect(_escalaDeLaInsignia(tester), greaterThan(1.2));
      await tester.pumpAndSettle();
      expect(_escalaDeLaInsignia(tester), 1);
    });

    testWidgets('CA_045_07 con reducir movimiento no pulsa', (tester) async {
      await _montar(
        tester,
        const PulsoInsignia(valor: 1, child: Text('3')),
        reducir: true,
      );
      await _montar(
        tester,
        const PulsoInsignia(valor: 2, child: Text('3')),
        reducir: true,
      );
      await tester.pump(const Duration(milliseconds: 180));
      expect(_escalaDeLaInsignia(tester), 1);
    });
  });

  double opacidadDe(WidgetTester tester, String texto) => tester
      .widget<Opacity>(
        find
            .ancestor(of: find.text(texto), matching: find.byType(Opacity))
            .first,
      )
      .opacity;

  group('KNOCK-288 EntradaK (cambio de pestaña)', () {
    testWidgets('KNOCK-288 al cambiar la clave entra desde 0.4 y 10 px', (
      tester,
    ) async {
      await _montar(tester, const EntradaK(clave: 0, child: Text('hola')));
      expect(opacidadDe(tester, 'hola'), 1);
      await _montar(tester, const EntradaK(clave: 1, child: Text('hola')));
      await tester.pump();
      expect(opacidadDe(tester, 'hola'), closeTo(.4, .01));
      await tester.pump(const Duration(milliseconds: 90));
      expect(opacidadDe(tester, 'hola'), allOf(greaterThan(.4), lessThan(1)));
      await tester.pumpAndSettle();
      expect(opacidadDe(tester, 'hola'), 1);
    });

    testWidgets('KNOCK-288 con reducir movimiento no se anima', (tester) async {
      await _montar(
        tester,
        const EntradaK(clave: 0, child: Text('hola')),
        reducir: true,
      );
      await _montar(
        tester,
        const EntradaK(clave: 1, child: Text('hola')),
        reducir: true,
      );
      await tester.pump();
      expect(opacidadDe(tester, 'hola'), 1);
    });

    testWidgets('KNOCK-288 el hijo conserva su estado al terminar', (
      tester,
    ) async {
      final llave = GlobalKey();
      await _montar(tester, EntradaK(clave: 0, child: SizedBox(key: llave)));
      final antes = llave.currentContext;
      await _montar(tester, EntradaK(clave: 1, child: SizedBox(key: llave)));
      await tester.pumpAndSettle();
      expect(llave.currentContext, same(antes));
    });
  });

  group('KNOCK-288 FundidoK (cuerpo de un desplegable)', () {
    testWidgets('KNOCK-288 aparece con un fundido de 0.18 s', (tester) async {
      await _montar(tester, const FundidoK(child: Text('hola')));
      expect(_opacidad(tester), 0);
      await tester.pump(const Duration(milliseconds: 180));
      expect(_opacidad(tester), 1);
    });

    testWidgets('KNOCK-288 con reducir movimiento ya está visible', (
      tester,
    ) async {
      await _montar(tester, const FundidoK(child: Text('hola')), reducir: true);
      expect(_opacidad(tester), 1);
    });
  });

  group('KNOCK-288 TransicionKnock', () {
    Future<void> abrir(WidgetTester tester, {required bool reducir}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(pageTransitionsTheme: pageTransitionsKnock),
          builder: (context, hijo) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reducir),
            child: hijo!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const Text('nueva')),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pump();
      // Un cuadro para empujar la ruta y otro para construirla.
      await tester.pump();
    }

    testWidgets('KNOCK-288 la pantalla nueva entra desde 0.4 de opacidad', (
      tester,
    ) async {
      await abrir(tester, reducir: false);
      expect(opacidadDe(tester, 'nueva'), closeTo(.4, .01));
      await tester.pump(const Duration(milliseconds: 180));
      expect(opacidadDe(tester, 'nueva'), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('KNOCK-288 con reducir movimiento entra sin animar', (
      tester,
    ) async {
      await abrir(tester, reducir: true);
      expect(
        find.ancestor(of: find.text('nueva'), matching: find.byType(Opacity)),
        findsNothing,
      );
      await tester.pumpAndSettle();
    });
  });

  group('KNOCK-288 hojas', () {
    testWidgets(
      'KNOCK-288 suben en 0.2 s y sin animar con reducir movimiento',
      (tester) async {
        late AnimationStyle normal, reducido;
        await _montar(
          tester,
          Builder(
            builder: (c) {
              normal = estiloHojaK(c);
              return const SizedBox();
            },
          ),
        );
        await _montar(
          tester,
          Builder(
            builder: (c) {
              reducido = estiloHojaK(c);
              return const SizedBox();
            },
          ),
          reducir: true,
        );
        expect(normal.duration, const Duration(milliseconds: 200));
        expect(reducido.duration, Duration.zero);
      },
    );
  });

  testWidgets('CA_045_07 el esqueleto de reputación se anuncia como cargando', (
    tester,
  ) async {
    await _montar(
      tester,
      const SingleChildScrollView(child: EsqueletoReputacion()),
      reducir: true,
    );
    expect(find.bySemanticsLabel(RegExp('Cargando')), findsOneWidget);
    expect(find.byType(BoneK), findsWidgets);
  });
}
