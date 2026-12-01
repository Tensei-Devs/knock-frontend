// Spec 045, CA-01: pantallas de Mi cuenta de la maqueta (avisos que se reciben,
// ayuda y sin conexión): abren, responden al toque y, sin API, no muestran las
// secciones que solo existen con datos reales.
import 'package:app/core/router/app_router.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

Future<ProviderContainer> _abrir(WidgetTester tester, String ruta) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  final c = await montarApp(tester, esTecnico: false, maqueta: true);
  // `push` para que la pantalla pueda cerrarse con «volver».
  c.read(appRouterProvider).push(ruta).ignore();
  await asentarMaqueta(tester);
  return c;
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await asentarMaqueta(tester);
}

/// Interruptores de la pantalla, en el orden en que se ven.
List<Sw> _interruptores(WidgetTester tester) =>
    tester.widgetList<Sw>(find.byType(Sw)).toList();

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_01 los avisos de tus servicios no se pueden apagar', (
    tester,
  ) async {
    await _abrir(tester, '/m/avisos-config');
    expect(find.text('Siempre activos'), findsOneWidget);
    final fijos = _interruptores(tester).take(3).toList();
    expect(fijos.map((s) => s.on), everyElement(isTrue));
    expect(fijos.map((s) => s.onTap), everyElement(isNull));
  });

  testWidgets('CA_045_01 un aviso opcional se enciende y se apaga', (
    tester,
  ) async {
    await _abrir(tester, '/m/avisos-config');
    final antes = maq.notifPref[0];
    await _tocar(tester, find.byType(Sw).at(3));
    expect(maq.notifPref[0], !antes);
    expect(_interruptores(tester)[3].on, !antes);
    await _tocar(tester, find.byType(Sw).at(3));
    expect(maq.notifPref[0], antes);
  });

  testWidgets('CA_045_01 la ayuda abre una respuesta y la vuelve a cerrar', (
    tester,
  ) async {
    await _abrir(tester, '/m/ayuda?t=0');
    final (primera, segunda) = (faq[0].$3[0], faq[0].$3[1]);
    expect(find.text(primera.$2), findsOneWidget);
    expect(find.text(segunda.$2), findsNothing);

    await _tocar(tester, find.text(segunda.$1));
    expect(find.text(segunda.$2), findsOneWidget);
    expect(find.text(primera.$2), findsNothing);

    await _tocar(tester, find.text(segunda.$1));
    expect(find.text(segunda.$2), findsNothing);
  });

  testWidgets('CA_045_01 cambiar de tema en la ayuda muestra sus preguntas', (
    tester,
  ) async {
    await _abrir(tester, '/m/ayuda?t=0');
    await _tocar(tester, find.widgetWithText(ChipK, faq[1].$1));
    expect(find.text(faq[1].$3[0].$1), findsOneWidget);
    expect(find.text(faq[1].$3[0].$2), findsOneWidget);
    expect(find.text(faq[0].$3[0].$1), findsNothing);
  });

  testWidgets('CA_045_02 sin API la ayuda no ofrece reportes ni bloqueos', (
    tester,
  ) async {
    await _abrir(tester, '/m/ayuda');
    expect(find.text('Mis reportes'), findsNothing);
    expect(find.text('Personas bloqueadas'), findsNothing);
  });

  testWidgets('CA_045_01 «Hablar con soporte» avisa que abre el chat', (
    tester,
  ) async {
    final avisos = <String>[];
    final sub = maq.avisos.stream.listen((a) => avisos.add(a.msg));
    addTearDown(sub.cancel);
    await _abrir(tester, '/m/ayuda');
    await _tocar(tester, find.text('Hablar con soporte'));
    expect(avisos, ['Abriendo el chat de soporte…']);
  });

  testWidgets('CA_045_01 sin internet, reintentar espera y vuelve atrás', (
    tester,
  ) async {
    final avisos = <String>[];
    final sub = maq.avisos.stream.listen((a) => avisos.add(a.msg));
    addTearDown(sub.cancel);
    await _abrir(tester, '/m/sin-conexion');
    expect(find.text('No hay internet'), findsOneWidget);

    await tester.tap(find.text('Volver a intentar'));
    await tester.pump();
    expect(find.text('Intentando…'), findsOneWidget);
    expect(avisos, isEmpty);

    await tester.pump(const Duration(milliseconds: 1600));
    await asentarMaqueta(tester);
    expect(avisos, ['Ya hay conexión']);
    expect(find.text('No hay internet'), findsNothing);
  });
}
