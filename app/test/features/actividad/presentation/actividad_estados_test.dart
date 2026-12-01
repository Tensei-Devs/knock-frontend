// Spec 020, CA-15: 429, 5xx y tiempo agotado en Actividad y en la lista de
// conversaciones, sin reintentar en bucle.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/domain/actividad_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/actividad_maqueta.dart';
import '../../../soporte/preparar_maqueta.dart';

const _casos = <(Failure, String)>[
  (
    DemasiadosIntentosFailure(espera: Duration(seconds: 30)),
    'Hiciste muchos intentos. Espera 30 segundos.',
  ),
  (
    ServicioNoDisponibleFailure(),
    'Algo salió mal de nuestro lado. Intenta de nuevo.',
  ),
];

void main() {
  prepararPruebasDeMaqueta();

  for (final (falla, texto) in _casos) {
    testWidgets('CA_020_15 Actividad con $falla muestra el aviso, no repite '
        'sola y «Reintentar» pide de nuevo', (tester) async {
      final repo = ActividadFalsa([servicio(1)])..falla = falla;
      await abrirActividad(tester, repo);
      expect(find.text(texto), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      expect(repo.cursores, [null]);

      repo.falla = null;
      await tester.tap(find.text('Reintentar'));
      await asentarMaqueta(tester);
      expect(repo.cursores, [null, null]);
      expect(find.text(texto), findsNothing);
      expect(find.text('Plomería'), findsOneWidget);
    });

    testWidgets('CA_020_15 la página siguiente con $falla avisa y espera un '
        'toque', (tester) async {
      final repo = ActividadFalsa([servicio(1)], siguiente: 'sig')
        ..paginas['sig'] = falla;
      await abrirActividad(tester, repo);
      await tester.tap(find.text('Cargar más'));
      await asentarMaqueta(tester);
      expect(find.text(texto), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      expect(repo.cursores, [null, 'sig']);
      repo.paginas['sig'] = PaginaDeActividad(items: [servicio(2)]);
      await tester.tap(find.text('Reintentar'));
      await asentarMaqueta(tester);
      expect(find.text('Plomería'), findsNWidgets(2));
    });

    testWidgets('CA_020_15 Conversaciones con $falla muestra el aviso con '
        '«Reintentar» sin bucle', (tester) async {
      final repo = ConversacionesPorPaginas()..error = falla;
      await montarConversaciones(tester, repo);
      expect(find.text(texto), findsOneWidget);
      await tester.pump(const Duration(minutes: 5));
      expect(repo.cursores, [null]);

      repo.error = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(repo.cursores, [null, null]);
      expect(find.text(texto), findsNothing);
    });
  }
}
