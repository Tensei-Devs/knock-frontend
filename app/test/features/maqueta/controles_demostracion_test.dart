// Spec 045, CA-01: cada control de las pantallas de la demostración (sin
// servidor) responde al toque sin lanzar excepciones. Cada control se prueba
// sobre la pantalla recién abierta.
import 'package:app/core/router/app_router.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/nav.dart' show mensajeroMaqueta;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/rutas_maqueta.dart';

/// Controles que se pueden tocar en la pantalla que está a la vista.
Finder _controles() => find
    .byWidgetPredicate(
      (w) =>
          (w is InkWell && w.onTap != null) ||
          (w is GestureDetector && w.onTap != null && w.child is! InkWell),
    )
    .hitTestable();

Future<void> _abrir(
  WidgetTester tester,
  String ruta, {
  void Function()? antes,
}) async {
  await tester.pumpWidget(const SizedBox());
  maq.resetAll();
  maq.loadDemo();
  maq.pv.seedDemo();
  antes?.call();
  final container = await montarApp(tester, esTecnico: true, maqueta: true);
  container.read(appRouterProvider).go('/inicio');
  await asentarMaqueta(tester);
  container.read(appRouterProvider).push(ruta).ignore();
  await asentarMaqueta(tester);
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await asentarMaqueta(tester);
}

/// Deja que terminen las esperas simuladas de la demostración.
Future<void> _terminar(WidgetTester tester) async {
  mensajeroMaqueta.currentState?.clearSnackBars();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(seconds: 5));
  }
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_01 una fila de servicio vacía no se guarda ni rompe la '
      'vista previa', (tester) async {
    fijarPantalla(tester, tamano: const Size(412, 2400));
    await _abrir(
      tester,
      '/m/tecnico/perfil',
      antes: () => maq.pv.me
        ..registered = true
        ..name = 'Persona Prueba'
        ..cats = {'plo'}
        ..svcs = [],
    );
    await _tocar(tester, find.text('Agregar servicio'));
    await _tocar(tester, find.text('Ver cómo lo ven los clientes'));
    expect(maq.pv.me.svcs, isEmpty);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Persona Prueba'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    maq.pv.dispose();
  });

  for (final (ruta, boton, elegida) in [
    ('/m/cita/j2', 'Reprogramar la cita', () => maq.job('j2')!.resched?.t),
    (
      '/trabajo',
      'Reprogramar la visita',
      () => maq.pv.visita('vr1')!.resched?.t,
    ),
  ]) {
    testWidgets('CA_045_01 «$boton» envía la hora elegida', (tester) async {
      fijarPantalla(tester, tamano: const Size(412, 2400));
      await _abrir(tester, ruta);
      await _tocar(tester, find.text(boton).first);
      await _tocar(tester, find.text('14:00').last);
      await _tocar(tester, find.text('Enviar cambio'));
      expect(elegida(), '14:00');
      await _terminar(tester);
      await tester.pumpWidget(const SizedBox());
      maq.pv.dispose();
    });
  }

  for (final (ruta, _) in pantallasMaqueta) {
    testWidgets('CA_045_01 $ruta: cada control responde sin errores', (
      tester,
    ) async {
      fijarPantalla(tester, tamano: const Size(412, 2400));
      await _abrir(tester, ruta);
      final total = _controles().evaluate().length;
      final fallos = <String>[];
      for (var i = 0; i < total; i++) {
        await _abrir(tester, ruta);
        if (i >= _controles().evaluate().length) continue;
        await tester.tap(_controles().at(i), warnIfMissed: false);
        await asentarMaqueta(tester);
        // Segundo toque: el último control que dejó a la vista el primero
        // (confirmar una hoja, un diálogo o un paso que se abre).
        final despues = _controles().evaluate().length;
        if (despues > 0) {
          await tester.tap(_controles().at(despues - 1), warnIfMissed: false);
          await asentarMaqueta(tester);
        }
        await _terminar(tester);
        final error = tester.takeException();
        if (error != null) fallos.add('control $i: $error');
      }
      expect(fallos, isEmpty, reason: ruta);
      await tester.pumpWidget(const SizedBox());
      maq.pv.dispose();
    });
  }
}
