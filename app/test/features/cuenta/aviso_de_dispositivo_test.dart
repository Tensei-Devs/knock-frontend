// Enmienda de la spec 049 (KNOCK-288): aviso proporcionado de teléfono o app
// modificados en Mi cuenta. Informa; nunca bloquea ni cierra la sesión.
import 'package:app/core/plataforma/integridad_dispositivo.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/verificacion/verificacion_providers.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';

final _es = lookupAppLocalizations(const Locale('es'));

void main() {
  testWidgets('CA_049_09 sin la política, Mi cuenta no muestra ningún aviso', (
    tester,
  ) async {
    await montarApp(tester, esTecnico: false);
    await tester.tap(enLaBarra('Mi cuenta'));
    await tester.pumpAndSettle();
    expect(find.text(_es.dispositivoAvisoTitulo), findsNothing);
    expect(find.text('Configuración'), findsOneWidget);
  });

  testWidgets('CA_049_E10 con riesgo alto y política aviso muestra el aviso '
      'y todo sigue funcionando', (tester) async {
    final c = await montarApp(
      tester,
      esTecnico: false,
      extra: [avisoDeDispositivoVisibleProvider.overrideWithValue(true)],
    );
    await tester.tap(enLaBarra('Mi cuenta'));
    await tester.pumpAndSettle();

    expect(find.text(_es.dispositivoAvisoTitulo), findsOneWidget);
    expect(find.text(_es.dispositivoAvisoCuerpo), findsOneWidget);
    // No se cierra la sesión ni se bloquea: Configuración sigue abierta.
    await tocarTexto(tester, 'Configuración');
    expect(ubicacion(c), Rutas.configuracion);
  });

  testWidgets('CA_049_E11 con las acciones limitadas, enviar la verificación '
      'no está disponible', (tester) async {
    final c = await montarApp(
      tester,
      esTecnico: false,
      extra: [accionesSensiblesLimitadasProvider.overrideWithValue(true)],
    );
    expect(c.read(envioDeVerificacionDisponibleProvider), isFalse);
  });
}
