import 'package:app/core/validacion/validadores.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TextEditingController> _montar(
  WidgetTester tester, {
  required TipoCampo tipo,
  int? maxLen,
  int lines = 1,
  bool opt = false,
  VoidCallback? alEnviar,
}) async {
  final c = TextEditingController();
  addTearDown(c.dispose);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              FieldK(
                label: 'Campo',
                c: c,
                tipo: tipo,
                maxLen: maxLen,
                lines: lines,
                opt: opt,
              ),
              // El envío solo se habilita con entrada válida.
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: c,
                builder: (_, v, _) => ElevatedButton(
                  onPressed: tipo.validar(v.text, obligatorio: !opt) == null
                      ? alEnviar
                      : null,
                  child: const Text('Enviar'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return c;
}

bool _botonActivo(WidgetTester tester) =>
    tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed !=
    null;

void main() {
  testWidgets('celular: letras no entran y el envío sigue bloqueado', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.celular, alEnviar: () {});
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(c.text, '');
    expect(_botonActivo(tester), isFalse);
  });

  testWidgets('celular: más de 10 dígitos se recortan a 10', (tester) async {
    final c = await _montar(tester, tipo: TipoCampo.celular, alEnviar: () {});
    await tester.enterText(find.byType(TextField), '771234567890123');
    await tester.pump();
    expect(c.text, '7712345678');
    expect(_botonActivo(tester), isTrue);
  });

  testWidgets('celular: pegado con +52, espacios y guiones se normaliza', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.celular, alEnviar: () {});
    await tester.enterText(find.byType(TextField), '+52 771-234-5678');
    await tester.pump();
    expect(c.text, '7712345678');
  });

  testWidgets('celular: con 9 dígitos el envío está bloqueado', (tester) async {
    await _montar(tester, tipo: TipoCampo.celular, alEnviar: () {});
    await tester.enterText(find.byType(TextField), '771234567');
    await tester.pump();
    expect(_botonActivo(tester), isFalse);
  });

  testWidgets('código: 6 dígitos exactos, 7 se corta, letras no entran', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.codigo, alEnviar: () {});
    await tester.enterText(find.byType(TextField), '12a34b56789');
    await tester.pump();
    expect(c.text, '123456');
    expect(_botonActivo(tester), isTrue);
  });

  testWidgets(
    'nombre: números y símbolos muestran el error y bloquean; vacío bloquea',
    (tester) async {
      final c = await _montar(tester, tipo: TipoCampo.nombre, alEnviar: () {});
      expect(_botonActivo(tester), isFalse);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();
      expect(_botonActivo(tester), isFalse);
      await tester.enterText(find.byType(TextField), 'Ana 123 <script>');
      await tester.pump();
      expect(c.text, 'Ana 123 <script>');
      expect(_botonActivo(tester), isFalse);
      expect(
        find.text('Usa solo letras, espacios, apóstrofo, guion o punto.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), "María-José O'Connor");
      await tester.pump();
      expect(_botonActivo(tester), isTrue);
    },
  );

  testWidgets('texto: 100 exactos entran, el 101 no, y avisa el límite', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.texto);
    await tester.enterText(find.byType(TextField), 'a' * 100);
    await tester.pump();
    expect(c.text.length, 100);
    expect(find.text('Llegaste al máximo de 100 caracteres.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'a' * 101);
    await tester.pump();
    expect(c.text.length, 100);
  });

  testWidgets('texto largo pegado (5000) se recorta al límite de 500', (
    tester,
  ) async {
    final c = await _montar(
      tester,
      tipo: TipoCampo.textoLargo,
      lines: 4,
      alEnviar: () {},
    );
    await tester.enterText(find.byType(TextField), 'x' * 5000);
    await tester.pump();
    expect(c.text.length, 500);
  });

  testWidgets('emojis y ataques se conservan como texto sin interpretarse', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.texto);
    for (final t in [
      '😀😀',
      '<script>alert(1)</script>',
      "' OR 1=1",
      r'{"$ne":null}',
      '../..',
    ]) {
      await tester.enterText(find.byType(TextField), t);
      await tester.pump();
      expect(c.text, t);
    }
  });

  testWidgets('monto: letras y decimales no entran; cero bloquea', (
    tester,
  ) async {
    final c = await _montar(tester, tipo: TipoCampo.monto, alEnviar: () {});
    await tester.enterText(find.byType(TextField), '12abc.5');
    await tester.pump();
    expect(c.text, '125');
    await tester.enterText(find.byType(TextField), '0');
    await tester.pump();
    expect(_botonActivo(tester), isFalse);
  });

  testWidgets('NUL y control se quitan', (tester) async {
    final c = await _montar(tester, tipo: TipoCampo.texto);
    await tester.enterText(find.byType(TextField), 'a\u0000b\u0007c');
    await tester.pump();
    expect(c.text, 'abc');
  });
}
