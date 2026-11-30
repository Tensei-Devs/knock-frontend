// Spec 045, enmienda del 2026-11-30 (cobertura nacional): sin lugares fijos ni
// expertos inventados en el entorno real.
import 'dart:io';

import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/maqueta/cobertura.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/mapa_google.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _vacio = 'Aún no hay técnicos en tu zona';

void main() {
  prepararPruebasDeMaqueta(alTerminar: () => maq.conEjemplos = true);

  testWidgets(
    'CA_045_E01 sin sesión el inicio no muestra expertos de ejemplo y lo dice',
    (tester) async {
      fijarPantalla(tester, tamano: tamanoMovil);
      final container = await montarApp(
        tester,
        esTecnico: false,
        maqueta: true,
        sesionIniciada: false,
        abrirEnEntrada: false,
      );
      container.read(appRouterProvider).go('/previa');
      await asentarMaqueta(tester);
      expect(find.text(_vacio), findsOneWidget);
      expect(find.textContaining('expertos cerca de ti'), findsNothing);
      for (final p in provs.values) {
        expect(find.text(p.name), findsNothing);
      }
    },
  );

  testWidgets(
    'CA_045_E02 con servidor, buscar sin sesión no muestra expertos de ejemplo',
    (tester) async {
      fijarPantalla(tester, tamano: tamanoMovil);
      final container = await montarApp(
        tester,
        esTecnico: false,
        maqueta: true,
        sesionIniciada: false,
        abrirEnEntrada: false,
        extra: [urlApiProvider.overrideWithValue('https://example.test')],
      );
      expect(maq.conEjemplos, isFalse);
      expect(maq.results(), isEmpty);
      container.read(appRouterProvider).go('/m/buscar');
      await asentarMaqueta(tester);
      expect(find.text(_vacio), findsOneWidget);
    },
  );

  test('CA_045_E02 sin ejemplos una solicitud no recibe cotizaciones', () {
    maq.resetAll();
    maq.conEjemplos = false;
    expect(maq.results(), isEmpty);
  });

  test('CA_045_E03 no hay colonia elegida por omisión', () {
    expect(UserData().col, isEmpty);
    expect(UserData().cp, isEmpty);
  });

  test('CA_045_E04 sin permiso de ubicación el mapa muestra todo México', () {
    expect(centroPorDefecto.latitude, closeTo(23.6, .5));
    expect(centroPorDefecto.longitude, closeTo(-102.5, .5));
    expect(zoomDeTodoElPais, lessThan(6));
  });

  test('CA_045_E05 la app no escribe la ciudad piloto ni sus coordenadas', () {
    // La prueba de concepto del mapa (`main_spike_mapa.dart`) no es la app.
    final fuentes = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'))
        .where((f) => !f.uri.path.contains('/spike/'));
    final lugares = RegExp(
      r'Tula|La Malinche|Empleados Tolteca|Cruz Azul|actopanHidalgo|Actopan, Hgo|42800|20\.05\d*, -99',
    );
    for (final f in fuentes) {
      if (f.path.endsWith('zonas_repository_simulado.dart')) continue;
      expect(
        lugares.firstMatch(f.readAsStringSync())?[0],
        isNull,
        reason: f.path,
      );
    }
  });

  Future<void> montarAviso(
    WidgetTester tester, {
    String? cp,
    VoidCallback? alEscribir,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PantallaFueraDeCobertura(
              enHoja: false,
              cp: cp,
              alCerrar: () {},
              alEscribirCodigo: alEscribir ?? () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('CA_045_E06 si la ubicación no cae en una colonia pide el '
      'código postal', (tester) async {
    var toques = 0;
    await montarAviso(tester, alEscribir: () => toques++);
    expect(find.text('No encontramos tu colonia'), findsOneWidget);
    await tester.tap(find.text('Escribir mi código postal'));
    expect(toques, 1);
    expect(find.textContaining('Explorar'), findsNothing);
  });

  testWidgets(
    'CA_045_E06 con un código sin colonias lo dice y deja corregirlo',
    (tester) async {
      await montarAviso(tester, cp: '00000');
      expect(find.text('¡Pronto estaremos cerca de ti!'), findsOneWidget);
      expect(find.text('Escribir otro código postal'), findsOneWidget);
    },
  );
}
