// Spec 018: pantallas del envío contra la API falsa. La cámara y la subida son
// dobles (la subida real no existe, §13). Solo datos ficticios.
import 'package:app/core/config/envio_de_verificacion.dart';
import 'package:app/features/maqueta/enviar_verificacion_real.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/accesibilidad.dart';
import '../../soporte/api_falsa.dart';
import '../../soporte/verificacion_falsa.dart';

Future<void> _montar(
  WidgetTester tester,
  ProviderContainer c, {
  double escala = 1,
}) async {
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: child!,
        ),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: EnviarVerificacionReal(nivel: NivelDeVerificacion.basica),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'CA_018_01 la casilla viene sin marcar y sin ella no se abre la cámara',
    (tester) async {
      final api = apiDeEnvio();
      final m = montarEnvio(api);
      await _montar(tester, m.c);

      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      expect(find.textContaining('Marca la casilla'), findsOneWidget);
      await tester.enterText(find.byType(TextField), curpFicticia);
      await _tocar(tester, find.text('Continuar'));

      expect(find.text('Tomar foto'), findsNothing);
      expect(m.fotos.pedidas, isEmpty);
      expect(api.llamadas, isEmpty);
    },
  );

  testWidgets('CA_018_04 consentimiento, dos fotos y envío a revisión', (
    tester,
  ) async {
    final api = apiDeEnvio();
    final m = montarEnvio(api);
    await _montar(tester, m.c);

    await _tocar(tester, find.byType(Checkbox));
    await tester.enterText(find.byType(TextField), 'abc');
    await _tocar(tester, find.text('Continuar'));
    expect(find.text('Revisa tu CURP: son 18 caracteres'), findsOneWidget);

    await tester.enterText(find.byType(TextField), curpFicticia);
    await _tocar(tester, find.text('Continuar'));
    await _tocar(tester, find.text('Tomar foto'));
    await _tocar(tester, find.text('Tomar foto'));
    expect(find.textContaining(curpFicticia), findsNothing);
    await _tocar(tester, find.text('Enviar'));

    expect(find.text('Revisamos en menos de 24 h'), findsOneWidget);
    expect(api.llamadas.where((l) => l.startsWith('POST')), [
      'POST me/verificacion',
      'POST me/verificacion/v-1/fotos/ine_frente/confirmar',
      'POST me/verificacion/v-1/fotos/selfie/confirmar',
      'POST me/verificacion/v-1/enviar',
    ]);
  });

  testWidgets(
    'CA_018_14 consentimiento, captura y revisión con texto al 200 %',
    (tester) async {
      final semantica = tester.ensureSemantics();
      final m = montarEnvio(apiDeEnvio());
      await _montar(tester, m.c, escala: 2);
      await expectAccesible(tester);

      await _tocar(tester, find.byType(Checkbox));
      await tester.enterText(find.byType(TextField), curpFicticia);
      await _tocar(tester, find.text('Continuar'));
      await expectAccesible(tester);

      await _tocar(tester, find.text('Tomar foto'));
      await _tocar(tester, find.text('Tomar foto'));
      await expectAccesible(tester);
      expect(tester.takeException(), isNull);
      semantica.dispose();
    },
  );

  testWidgets('CA_018_01 con el envío apagado no pide nada', (tester) async {
    final api = apiDeEnvio();
    final c = contenedorConApi(
      api,
      extra: [envioDeVerificacionActivoProvider.overrideWithValue(false)],
    );
    await _montar(tester, c);

    expect(find.textContaining('todavía no está disponible'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(api.llamadas, isEmpty);
  });
}
