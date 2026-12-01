// Spec 017 (R-01, R-06, R-07, D-02): el paso de zona de «Completar perfil».
import 'package:app/core/errores/failure.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/montar_paso_de_zona.dart' show buscarCp, tocar;
import '../../soporte/zona_falsa.dart';

Future<(ProviderContainer, PerfilConZonaFalso)> _hastaLaZona(
  WidgetTester tester,
) async {
  final perfil = PerfilConZonaFalso();
  final c = await montarApp(
    tester,
    esTecnico: false,
    extra: [
      perfilRepositoryProvider.overrideWithValue(perfil),
      zonasRepositoryProvider.overrideWithValue(ZonasFalsas()),
    ],
  );
  expect(ubicacion(c), Rutas.completarPerfil);
  await tester.enterText(find.byType(TextFormField), 'Ana López');
  await tocar(tester, 'Continuar');
  expect(find.text('¿Dónde buscas expertos?'), findsOneWidget);
  expect(perfil.guardados, isEmpty);
  return (c, perfil);
}

Future<void> _elegirCentro(WidgetTester tester) async {
  await buscarCp(tester, '42800');
  await tocar(tester, 'Centro');
  await tocar(tester, 'Confirmar');
}

void main() {
  testWidgets('CA_017_07 confirmar la colonia la guarda en el perfil y en el '
      'teléfono, y la tarjeta la muestra', (tester) async {
    final (c, perfil) = await _hastaLaZona(tester);

    await _elegirCentro(tester);

    expect(perfil.guardados.single, (
      nombre: 'Ana López',
      zona: (colonia: 'Centro', codigoPostal: '42800'),
    ));
    expect(c.read(zonaLocalRepositoryProvider).leer()!.id, 'col-1');
    await tocar(tester, 'Empezar');
    expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);
  });

  testWidgets('CA_017_06 «Ahora no» completa el registro sin colonia', (
    tester,
  ) async {
    final (c, perfil) = await _hastaLaZona(tester);

    await tocar(tester, 'Ahora no');

    expect(perfil.guardados.single, (nombre: 'Ana López', zona: null));
    expect(c.read(zonaLocalRepositoryProvider).leer(), isNull);
    await tocar(tester, 'Empezar');
    expect(find.text('Elige tu zona para ver expertos cerca'), findsOneWidget);
  });

  testWidgets('CA_017_E01 un 422 de la colonia pide elegirla otra vez', (
    tester,
  ) async {
    final (c, perfil) = await _hastaLaZona(tester);
    perfil.errorAlGuardarZona = const DatosRechazadosFailure();

    await _elegirCentro(tester);

    expect(find.textContaining('No pudimos guardar esa colonia'), findsOne);
    expect(find.text('¿Dónde buscas expertos?'), findsOneWidget);
    expect(find.text('¡Listo, ya entraste!'), findsNothing);
    expect(c.read(zonaLocalRepositoryProvider).leer(), isNull);
  });

  testWidgets('CA_017_10 sin servicio, «Reintentar» vuelve a mandar la '
      'colonia', (tester) async {
    final (_, perfil) = await _hastaLaZona(tester);
    perfil.errorAlGuardarZona = const ServicioNoDisponibleFailure();

    await _elegirCentro(tester);
    expect(find.text('¡Listo, ya entraste!'), findsNothing);
    perfil.errorAlGuardarZona = null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(perfil.guardados.single.zona!.colonia, 'Centro');
    expect(find.text('¡Listo, ya entraste!'), findsOneWidget);
  });

  testWidgets('CA_017_06 desde la zona se puede regresar a cambiar el nombre', (
    tester,
  ) async {
    await _hastaLaZona(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('¿Cómo te llamas?'), findsOneWidget);
    expect(find.text('Ana López'), findsOneWidget);
  });
}
