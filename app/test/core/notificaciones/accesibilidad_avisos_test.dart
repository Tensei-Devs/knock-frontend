// Spec 024, CA-17: el aviso dentro de la app y la sección de avisos con lector
// de pantalla y texto al 200 % en 320 × 640.
import 'package:app/core/preferencias/preferencias_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/tema/contraste.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/accesibilidad.dart';
import '../../soporte/avisos.dart';
import '../../soporte/montar_avisos.dart';
import '../../soporte/pantalla_maqueta.dart';

final _es = lookupAppLocalizations(const Locale('es'));
const _frase = 'Recibiste una cotización. Ábrela para compararla.';

void main() {
  for (final modo in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('CA_024_17 el aviso se anuncia completo, no se corta y '
        'contrasta (${modo.name})', (tester) async {
      final semantica = tester.ensureSemantics();
      fijarPantalla(tester, tamano: const Size(320, 640), escalaDeTexto: 2);
      final app = await montarConAvisos(tester);
      app.contenedor.read(preferenciasProvider.notifier).cambiarTema(modo);
      await tester.pumpAndSettle();

      app.servicio.recibir(cargaValida('cotizacion_nueva'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(_frase), findsOneWidget);
      expect(find.bySemanticsLabel(_es.avisoVer), findsOneWidget);
      final ver = tester.getSize(find.widgetWithText(TextButton, _es.avisoVer));
      expect(ver.height, greaterThanOrEqualTo(48));
      expect(ver.width, greaterThanOrEqualTo(48));
      await expectAccesible(tester);

      final tema = Theme.of(tester.element(find.byType(SnackBar)));
      final fondo =
          tema.snackBarTheme.backgroundColor ?? tema.colorScheme.inverseSurface;
      for (final texto in [
        _es.avisoCotizacionNuevaTitulo,
        _es.avisoCotizacionNuevaCuerpo,
        _es.avisoVer,
      ]) {
        final elemento = tester.element(find.text(texto));
        final color = DefaultTextStyle.of(elemento).style.color!;
        expect(
          relacionDeContraste(color, fondo),
          greaterThanOrEqualTo(4.5),
          reason: texto,
        );
        final caja = tester.getRect(find.text(texto));
        expect(caja.left, greaterThanOrEqualTo(0), reason: texto);
        expect(caja.right, lessThanOrEqualTo(320), reason: texto);
        expect(caja.top, greaterThanOrEqualTo(0), reason: texto);
        expect(caja.bottom, lessThanOrEqualTo(640), reason: texto);
      }
      semantica.dispose();
    });
  }

  testWidgets('CA_024_17 la sección de avisos de Configuración cumple', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    fijarPantalla(tester, tamano: const Size(320, 640), escalaDeTexto: 2);
    final app = await montarConAvisos(tester);
    app.contenedor.read(appRouterProvider).go(Rutas.configuracion);
    await tester.pumpAndSettle();

    for (final texto in [
      _es.avisosCotizaciones,
      _es.avisosMensajes,
      _es.avisosVisitas,
    ]) {
      final interruptor = find.widgetWithText(SwitchListTile, texto);
      await tester.ensureVisible(interruptor);
      await tester.pumpAndSettle();
      expect(tester.getSize(interruptor).height, greaterThanOrEqualTo(48));
      await expectAccesible(tester);
    }
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });
}
