// KNOCK-288: el mapa de Inicio marca dónde está la persona (punto y zona
// aproximada) solo con permiso de ubicación; sin permiso no inventa ninguna.
import 'package:app/features/inicio/domain/ubicacion_repository.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/inicio/presentation/mapa/mi_ubicacion_controller.dart';
import 'package:app/features/maqueta/mapa_google.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../soporte/preparar_maqueta.dart';
import '../inicio/presentation/mapa/fakes_ubicacion.dart';

Future<ControlMapaGoogle> _montar(
  WidgetTester tester,
  UbicacionFalsa ubicacion,
) async {
  final control = ControlMapaGoogle();
  addTearDown(control.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [ubicacionRepositoryProvider.overrideWithValue(ubicacion)],
      child: MaterialApp(
        home: Scaffold(
          body: MapaGoogleKnock(
            expertos: const [],
            alTocarExperto: (_) {},
            control: control,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return control;
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets(
    'KNOCK-288 con permiso marca el punto y una zona del radio que dio el sistema',
    (tester) async {
      final control = await _montar(
        tester,
        UbicacionFalsa(
          const Concedida(
            latitud: 20.06,
            longitud: -99.34,
            precisionMetros: 1500,
          ),
        ),
      );

      expect(control.yo, const LatLng(20.06, -99.34));
      final zona = zonaDeUbicacion(control).single;
      expect(zona.center, const LatLng(20.06, -99.34));
      expect(zona.radius, 1500);
    },
  );

  testWidgets(
    'KNOCK-288 sin permiso no hay punto ni zona y no se pide el permiso',
    (tester) async {
      final ubicacion = UbicacionFalsa(const Denegada(), permiso: false);
      final control = await _montar(tester, ubicacion);

      expect(control.yo, isNull);
      expect(zonaDeUbicacion(control), isEmpty);
      expect(ubicacion.llamadas, 0);
    },
  );

  test(
    'KNOCK-288 «Mi ubicación» con permiso marca la zona con la precisión leída',
    () async {
      final contenedor = ProviderContainer(
        overrides: [
          ubicacionRepositoryProvider.overrideWithValue(
            UbicacionFalsa(
              const Concedida(
                latitud: 20.05,
                longitud: -99.3,
                precisionMetros: 2500,
              ),
            ),
          ),
        ],
      );
      addTearDown(contenedor.dispose);
      final control = ControlMapaGoogle();
      addTearDown(control.dispose);

      await contenedor
          .read(miUbicacionControllerProvider.notifier)
          .centrar(control);

      expect(control.yo, const LatLng(20.05, -99.3));
      expect(control.radioYo, 2500);
    },
  );

  test('KNOCK-288 «Mi ubicación» sin permiso no marca nada', () async {
    final contenedor = ProviderContainer(
      overrides: [
        ubicacionRepositoryProvider.overrideWithValue(
          UbicacionFalsa(const Denegada(), permiso: false),
        ),
      ],
    );
    addTearDown(contenedor.dispose);
    final control = ControlMapaGoogle();
    addTearDown(control.dispose);

    await contenedor
        .read(miUbicacionControllerProvider.notifier)
        .centrar(control);

    expect(control.yo, isNull);
    expect(zonaDeUbicacion(control), isEmpty);
  });

  test('KNOCK-288 la zona nunca aparenta ser un punto exacto', () {
    expect(radioDeZonaAproximada(null), radioAproximadoPorDefecto);
    expect(radioDeZonaAproximada(0), radioAproximadoPorDefecto);
    expect(radioDeZonaAproximada(8), 100);
    expect(radioDeZonaAproximada(1800), 1800);
  });
}
