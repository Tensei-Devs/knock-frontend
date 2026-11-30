// Spec 020, CA-01, CA-05, CA-06 y CA-17: la pantalla Actividad (maqueta, spec
// 045 E-01).
import 'package:app/features/actividad/domain/actividad_repository.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/maqueta/pantallas_solicitud.dart'
    show SolicitarScreen;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/actividad_maqueta.dart';
import '../../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_020_01 separa «En curso» y «Terminados» en ese orden', (
    tester,
  ) async {
    await abrirActividad(
      tester,
      ActividadFalsa([
        servicio(1, estado: EstadoSolicitud.cancelada, oficio: 'Mecánica'),
        servicio(2),
      ]),
    );
    double y(String texto) => tester.getTopLeft(find.text(texto)).dy;
    expect(y('En curso'), lessThan(y('Plomería')));
    expect(y('Plomería'), lessThan(y('Terminados')));
    expect(y('Terminados'), lessThan(y('Mecánica')));
  });

  testWidgets('CA_020_05 sin servicios invita a pedir la primera cotización y '
      'abre una solicitud nueva', (tester) async {
    await abrirActividad(tester, ActividadFalsa(const []));
    expect(find.text('Aún no tienes servicios'), findsOneWidget);
    await tester.tap(find.text('Pedir mi primera cotización'));
    await asentarMaqueta(tester);
    expect(find.byType(SolicitarScreen), findsOneWidget);
  });

  testWidgets('CA_020_06 al llegar al final pide la página siguiente una sola '
      'vez', (tester) async {
    final repo = ActividadFalsa([
      for (var i = 1; i <= 20; i++) servicio(i),
    ], siguiente: 'sig');
    repo.paginas['sig'] = PaginaDeActividad(
      items: [
        servicio(20),
        servicio(21, oficio: 'Mecánica'),
      ],
    );
    await abrirActividad(tester, repo);
    expect(repo.cursores, [null]);
    expect(find.text('Cargar más'), findsOneWidget);

    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -20000),
      8000,
    );
    await asentarMaqueta(tester);

    expect(repo.cursores, [null, 'sig']);
    expect(find.text('Plomería'), findsNWidgets(20));
    expect(find.text('Mecánica'), findsOneWidget);
    expect(find.text('Cargar más'), findsNothing);
  });

  testWidgets('CA_020_17 la tarjeta cabe al 200 % y sus controles miden 48 '
      'dp', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrirActividad(
      tester,
      ActividadFalsa([
        servicio(1, estado: EstadoSolicitud.cotizando, cotizaciones: 3),
      ]),
      conversaciones: ConversacionesPorPaginas([
        [conversacionDe(1, texto: 'Hola', noLeidos: 1)],
      ]),
      tamano: const Size(320, 640),
      escala: 2,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });
}
