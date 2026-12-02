// KNOCK-288 (spec 029, SEL-A1): el cambio de número y la recuperación no piden
// ni dicen que se comparó una selfie, aunque la cuenta esté verificada. Solo
// datos ficticios.
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/pantallas_cuenta.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

Future<void> _escribir(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(TextField).first, texto);
  await asentarMaqueta(tester);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta();

  for (final verificada in [false, true]) {
    testWidgets('CA_029_E01 recuperar el acceso (verificada: $verificada) va '
        'a soporte y no menciona una selfie', (tester) async {
      fijarPantalla(tester, tamano: tamanoMovil);
      maq.pv.status = verificada ? 'verificado' : 'sin';
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => cambiarNumero(context, recuperar: true),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      maq.user.phone = '';
      await _tocar(tester, 'abrir');

      await _escribir(tester, '7711234567');
      await _tocar(tester, 'Continuar');
      await _escribir(tester, '7719876543');
      await _tocar(tester, 'Enviarme el código');
      await _escribir(tester, '123456');
      await _tocar(tester, 'Confirmar');

      expect(find.text('Soporte revisará tu caso'), findsOneWidget);
      expect(find.textContaining('selfie', findRichText: true), findsNothing);
      expect(find.textContaining('Selfie', findRichText: true), findsNothing);
    });
  }
}
