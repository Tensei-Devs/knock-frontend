// Spec 020, CA-06 y CA-07: lista paginada y solicitud ajena, con la API
// simulada.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../soporte/actividad_maqueta.dart';
import '../../../soporte/api_falsa.dart';

Map<String, Object?> _fila(int n) => {
  'id': idDeServicio(n),
  'estado': 'enviada',
  'oficioNombre': 'Plomería',
  'coloniaNombre': 'Centro',
  'dia': '2026-11-20',
  'franja': 'tarde',
  'totalFotos': 0,
  'totalCotizaciones': 0,
  'venceEn': '2026-11-19T18:00:00Z',
  'creadoEn': '2026-11-17T18:00:00Z',
  'visitaId': null,
};

ProviderContainer _contenedor(ApiFalsa api) {
  final c = contenedorConApi(api);
  addTearDown(c.dispose);
  c.listen(solicitudesRealesControllerProvider, (_, _) {});
  return c;
}

void main() {
  test('CA_020_06 pide 20 por página, sigue el cursor al pedir más y no '
      'duplica', () async {
    final api = ApiFalsa((p) {
      final segunda = p.url.queryParameters['Cursor'] == 'sig';
      return jsonOk({
        'items': segunda
            // La 20 se repite entre páginas: no se muestra dos veces.
            ? [_fila(20), _fila(21)]
            : [for (var i = 1; i <= 20; i++) _fila(i)],
        'nextCursor': segunda ? null : 'sig',
      });
    });
    final c = _contenedor(api);
    final control = c.read(solicitudesRealesControllerProvider.notifier);
    expect(
      await c.read(solicitudesRealesControllerProvider.future),
      hasLength(20),
    );
    expect(control.hayMas, isTrue);
    expect(api.peticiones, hasLength(1));

    await Future.wait([control.cargarMas(), control.cargarMas()]);
    final todas = c.read(solicitudesRealesControllerProvider).requireValue;
    expect(todas, hasLength(21));
    expect({for (final s in todas) s.id}, hasLength(21));
    expect(control.hayMas, isFalse);
    await control.cargarMas();

    expect(
      [for (final p in api.peticiones) p.url.queryParameters],
      [
        {'Limit': '20'},
        {'Cursor': 'sig', 'Limit': '20'},
      ],
    );
    expect(api.peticiones.every((p) => p.autorizacion != null), isTrue);
  });

  test('CA_020_06 si falla la página siguiente conserva la lista y espera a '
      'que la persona lo pida', () async {
    var fallar = true;
    final api = ApiFalsa((p) {
      if (p.url.queryParameters['Cursor'] == null) {
        return jsonOk({
          'items': [_fila(1)],
          'nextCursor': 'sig',
        });
      }
      if (fallar) return http.Response('', 500);
      return jsonOk({
        'items': [_fila(2)],
        'nextCursor': null,
      });
    });
    final c = _contenedor(api);
    final control = c.read(solicitudesRealesControllerProvider.notifier);
    await c.read(solicitudesRealesControllerProvider.future);
    await control.cargarMas();
    expect(control.fallaAlCargarMas, isA<ServicioNoDisponibleFailure>());
    expect(
      c.read(solicitudesRealesControllerProvider).requireValue,
      hasLength(1),
    );
    expect(api.peticiones, hasLength(2));

    fallar = false;
    await control.cargarMas();
    expect(control.fallaAlCargarMas, isNull);
    expect(
      c.read(solicitudesRealesControllerProvider).requireValue,
      hasLength(2),
    );
  });

  test('CA_020_07 la solicitud ajena responde 404 y se lee como no '
      'disponible', () async {
    final api = ApiFalsa((_) => http.Response('', 404));
    final c = _contenedor(api);
    await expectLater(
      c.read(solicitudesRealesRepositoryProvider).obtener(idDeServicio(9)),
      throwsA(isA<NoEncontradoFailure>()),
    );
  });
}
