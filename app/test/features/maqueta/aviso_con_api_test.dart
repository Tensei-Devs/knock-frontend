// KNOCK-288, punto 2: con API configurada el aviso de privacidad es el de la
// landing y la maqueta no muestra la fecha de ejemplo; sin API queda el texto
// de ejemplo. Solo datos ficticios.
import 'package:app/core/config/aviso_de_privacidad.dart';
import 'package:app/core/config/terminos.dart';
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/maqueta/pantallas_cuenta.dart' show TerminosScreen;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

class _Abridor implements AbridorDeEnlaces {
  final abiertos = <Uri>[];

  @override
  Future<bool> abrir(Uri direccion) async {
    abiertos.add(direccion);
    return true;
  }
}

String _textos(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
    .join('\n');

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_288_04 con API, Configuración abre el aviso de la landing', (
    tester,
  ) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final abridor = _Abridor();
    final container = await montarApp(
      tester,
      esTecnico: false,
      maqueta: true,
      extra: [
        urlApiProvider.overrideWithValue(urlApiPrueba),
        abridorDeEnlacesProvider.overrideWithValue(abridor),
      ],
    );
    container.read(appRouterProvider).go('/cuenta/configuracion');
    await asentarMaqueta(tester);

    await tester.ensureVisible(find.text('Aviso de privacidad'));
    await tester.tap(find.text('Aviso de privacidad'));
    await asentarMaqueta(tester);

    expect(abridor.abiertos, [urlDelAvisoDePrivacidad]);
    expect(
      find.text('Última actualización: 15 de septiembre de 2026'),
      findsNothing,
    );
  });

  testWidgets('CA_288_05 con API, aviso y términos no llevan la fecha fija '
      '«15 de sep 2026»', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final container = await montarApp(
      tester,
      esTecnico: false,
      maqueta: true,
      extra: [urlApiProvider.overrideWithValue(urlApiPrueba)],
    );
    // Los términos con API abren la landing (spec 028, TER-A2).
    for (final (ruta, pliegue) in [
      ('/m/aviso-privacidad', 'Leer el aviso completo'),
    ]) {
      container.read(appRouterProvider).go(ruta);
      await asentarMaqueta(tester);
      await tester.tap(find.text(pliegue));
      await asentarMaqueta(tester);
      expect(_textos(tester), isNot(contains('15 de sep')));
      expect(_textos(tester), isNot(contains('15 de septiembre')));
    }
  });

  testWidgets('CA_028_E02 con API, Configuración abre los términos de la '
      'landing y no la pantalla de la maqueta', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final abridor = _Abridor();
    final container = await montarApp(
      tester,
      esTecnico: false,
      maqueta: true,
      extra: [
        urlApiProvider.overrideWithValue(urlApiPrueba),
        abridorDeEnlacesProvider.overrideWithValue(abridor),
      ],
    );
    container.read(appRouterProvider).go('/cuenta/configuracion');
    await asentarMaqueta(tester);

    await tester.ensureVisible(find.text('Términos y condiciones'));
    await tester.tap(find.text('Términos y condiciones'));
    await asentarMaqueta(tester);

    expect(abridor.abiertos, [urlDeLosTerminos]);
    expect(find.byType(TerminosScreen), findsNothing);

    // Una ruta directa a la pantalla de la maqueta también abre la landing.
    container.read(appRouterProvider).go('/m/terminos');
    await asentarMaqueta(tester);
    expect(abridor.abiertos, [urlDeLosTerminos, urlDeLosTerminos]);
    expect(find.byType(TerminosScreen), findsNothing);
  });

  testWidgets('CA_028_E02 sin API los términos son la pantalla de la maqueta', (
    tester,
  ) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final container = await montarApp(
      tester,
      esTecnico: false,
      maqueta: true,
      extra: [urlApiProvider.overrideWithValue('')],
    );
    container.read(appRouterProvider).go('/m/terminos');
    await asentarMaqueta(tester);

    expect(find.byType(TerminosScreen), findsOneWidget);
  });

  testWidgets('sin API el aviso conserva el texto de ejemplo', (tester) async {
    fijarPantalla(tester, tamano: tamanoMovil);
    final container = await montarApp(
      tester,
      esTecnico: false,
      maqueta: true,
      extra: [urlApiProvider.overrideWithValue('')],
    );
    container.read(appRouterProvider).go('/m/aviso-privacidad');
    await asentarMaqueta(tester);

    expect(_textos(tester), contains('15 de sep 2026'));
  });
}
