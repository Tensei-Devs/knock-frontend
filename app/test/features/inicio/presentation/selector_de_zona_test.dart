// Spec 017 (R-01, R-05, R-11, R-12): elegir la colonia por código postal o
// ubicación y ver la zona sin cobertura.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/inicio/data/zona_mapper.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import '../../../soporte/montar_paso_de_zona.dart';

void main() {
  testWidgets('CA_017_03 busca por código postal, elige, cambia y confirma', (
    tester,
  ) async {
    final p = PasoMontado();
    await p.montar(tester);

    await p.buscar(tester, '42800');
    expect(p.zonas.pedidos, ['42800']);
    expect(find.text('Centro'), findsOneWidget);
    await tocar(tester, 'San Marcos');
    expect(find.text('San Marcos, C.P. 42800'), findsOneWidget);
    expect(p.confirmadas, isEmpty);

    await tocar(tester, 'Cambiar');
    await tocar(tester, 'Centro');
    await tocar(tester, 'Confirmar');

    expect(p.confirmadas.single.id, 'col-1');
  });

  testWidgets('CA_017_03 con varios municipios la lista se agrupa', (
    tester,
  ) async {
    final p = PasoMontado()
      ..zonas.respuesta = ZonaMapper.zonaDesdeContrato(const {
        'enCobertura': true,
        'ciudadPiloto': 'Tula de Allende',
        'colonias': [
          {'id': '1', 'nombre': 'Norte', 'cp': '42800', 'municipio': 'Uno'},
          {'id': '2', 'nombre': 'Sur', 'cp': '42800', 'municipio': 'Dos'},
        ],
      });
    await p.montar(tester);

    await p.buscar(tester, '42800');

    expect(find.text('Uno'), findsOneWidget);
    expect(find.text('Dos'), findsOneWidget);
  });

  test(
    'CA_017_04 la ciudad piloto llega como texto, como dice el contrato',
    () {
      final zona = ZonaMapper.zonaDesdeContrato(const {
        'enCobertura': false,
        'ciudadPiloto': 'Tula de Allende',
        'colonias': <Object?>[],
      });

      expect(zona.ciudadPiloto, 'Tula de Allende');
      expect(
        () => ZonaMapper.zonaDesdeContrato(const {
          'enCobertura': false,
          'ciudadPiloto': true,
          'colonias': <Object?>[],
        }),
        throwsA(isA<DatosInvalidosFailure>()),
      );
    },
  );

  testWidgets('CA_017_E04 la zona acredita a GeoNames', (tester) async {
    final p = PasoMontado();
    await p.montar(tester);

    expect(
      find.text('Códigos postales y colonias: GeoNames (CC BY 4.0)'),
      findsOneWidget,
    );
  });

  testWidgets('CA_017_04 sin colonias para el código lo dice sin nombrar una '
      'ciudad y ofrece avisar', (tester) async {
    final p = PasoMontado()..zonas.fueraDeCobertura();
    await p.montar(tester);

    await p.buscar(tester, '99999');

    expect(
      find.text('Aún no tenemos ese código postal. Revisa los 5 números.'),
      findsOneWidget,
    );
    expect(find.textContaining('Por ahora solo atendemos'), findsNothing);
    expect(find.text('Avísame cuando lleguen'), findsOneWidget);
  });

  testWidgets(
    'CA_017_E03 por ubicación sin cobertura pide el código postal para '
    'avisar',
    (tester) async {
      final p = PasoMontado()
        ..colonias.respuesta = const ResultadoColonia(enCobertura: false);
      await p.montar(tester);

      await tocar(tester, 'Usar mi ubicación');
      await tocar(tester, 'Continuar');

      expect(
        find.text(
          'No encontramos tu colonia con tu ubicación. Escribe tu código '
          'postal.',
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Código postal para avisarte'),
        '99999',
      );
      await tocar(tester, 'Avísame cuando lleguen');
      expect(p.listaEspera.registros.single.cp, '99999');
    },
  );

  testWidgets('CA_017_01 la colonia del punto se propone y se confirma', (
    tester,
  ) async {
    final p = PasoMontado();
    await p.montar(tester);

    await tocar(tester, 'Usar mi ubicación');
    await tocar(tester, 'Continuar');
    expect(find.text('Centro, C.P. 42800'), findsOneWidget);
    expect(p.confirmadas, isEmpty);
    await tocar(tester, 'Confirmar');

    expect(p.confirmadas.single.nombre, 'Centro');
  });

  testWidgets('CA_017_06 «Ahora no» no confirma ninguna colonia', (
    tester,
  ) async {
    final p = PasoMontado();
    await p.montar(tester);

    await tocar(tester, 'Ahora no');

    expect(p.omitidas, 1);
    expect(p.confirmadas, isEmpty);
    expect(p.zonas.pedidos, isEmpty);
  });

  testWidgets('CA_017_08 un código incompleto no llama a la API', (
    tester,
  ) async {
    final p = PasoMontado();
    await p.montar(tester);

    await p.buscar(tester, '428');

    expect(
      find.text('Escribe los 5 números de tu código postal.'),
      findsOneWidget,
    );
    expect(p.zonas.pedidos, isEmpty);
  });

  for (final (falla, texto) in <(Failure, String)>[
    (
      const ServicioNoDisponibleFailure(sinConexion: true),
      'Sin conexión. Intenta de nuevo cuando tengas señal.',
    ),
    (
      const ServicioNoDisponibleFailure(),
      'Algo salió mal de nuestro lado. Intenta de nuevo.',
    ),
    (
      const DemasiadosIntentosFailure(espera: Duration(seconds: 30)),
      'Hiciste muchos intentos. Espera 30 segundos.',
    ),
    (
      const DatosRechazadosFailure(),
      'Escribe los 5 números de tu código postal.',
    ),
  ]) {
    testWidgets('CA_017_10 $falla muestra su texto y no reintenta sola', (
      tester,
    ) async {
      final p = PasoMontado()..zonas.error = falla;
      await p.montar(tester);

      await p.buscar(tester, '42800');
      await tester.pump(const Duration(minutes: 1));

      expect(find.text(texto), findsOneWidget);
      expect(p.zonas.pedidos, hasLength(1));
      if (falla is! DatosRechazadosFailure) {
        p.zonas.error = null;
        await tocar(tester, 'Reintentar');
        expect(find.text('Centro'), findsOneWidget);
      }
    });
  }
}
