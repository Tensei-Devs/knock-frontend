// Specs 026 y 036 (CA-01, KNOCK-48): quién es técnico lo dice el servidor. El
// perfil de técnico vive en Mercado y el `esTecnico` de `GET /me` puede seguir
// en falso después del alta. Solo datos ficticios.
import 'dart:async';

import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';

const _tecnico = {
  'id': 'tec-1',
  'nombre': 'Ana López',
  'oficios': ['plo'],
  'atencion': 'domicilio',
  'estado': 'activo',
  'verificacion': 'ninguna',
};

ApiFalsa _servidor(
  FutureOr<http.Response> Function() miPerfilDeTecnico, {
  bool esTecnico = false,
}) => ApiFalsa((p) {
  if (p.ruta == 'me') {
    return jsonOk({...perfilJson(), 'esTecnico': esTecnico});
  }
  if (p.ruta == 'tecnicos/me') return miPerfilDeTecnico();
  return http.Response('', 404);
});

/// Carga el perfil y deja anotado cada cambio del rol.
Future<(ProviderContainer, List<bool>)> _cargar(ApiFalsa api) async {
  final c = contenedorConApi(api);
  addTearDown(c.dispose);
  final cambios = <bool>[];
  c.listen(esTecnicoProvider, (_, valor) => cambios.add(valor));
  c.listen(perfilControllerProvider, (_, _) {});
  await c.read(perfilControllerProvider.future);
  await pumpEventQueue();
  return (c, cambios);
}

Future<void> _recargar(ProviderContainer c) async {
  c.invalidate(perfilControllerProvider);
  await c.read(perfilControllerProvider.future);
  await pumpEventQueue();
}

void main() {
  test('CA_036_01 con perfil de técnico en el servidor tiene Trabajo aunque '
      'GET /me diga que no', () async {
    final (c, _) = await _cargar(_servidor(() => jsonOk(_tecnico)));

    expect(c.read(esTecnicoProvider), isTrue);
  });

  test('CA_036_01 volver a pedir el perfil tras el alta no quita Trabajo ni '
      'por un momento', () async {
    final api = _servidor(() => jsonOk(_tecnico));
    final (c, cambios) = await _cargar(api);
    cambios.clear();

    await _recargar(c);

    expect(c.read(esTecnicoProvider), isTrue);
    expect(cambios, isEmpty);
  });

  test('CA_036_01 sin perfil de técnico (404) no hay Trabajo', () async {
    final api = _servidor(() => http.Response('', 404));
    final (c, _) = await _cargar(api);

    expect(c.read(esTecnicoProvider), isFalse);
    expect(api.llamadas, contains('GET tecnicos/me'));
  });

  test('CA_036_01 si la consulta falla, el rol que ya se tenía se '
      'conserva', () async {
    var falla = false;
    final (c, _) = await _cargar(
      _servidor(() => falla ? http.Response('', 503) : jsonOk(_tecnico)),
    );
    falla = true;

    await _recargar(c);

    expect(c.read(esTecnicoProvider), isTrue);
  });

  test('CA_026 si GET /me ya lo dice, no se consulta Mercado', () async {
    final api = _servidor(() => http.Response('', 404), esTecnico: true);
    final (c, _) = await _cargar(api);

    expect(c.read(esTecnicoProvider), isTrue);
    expect(api.llamadas, isNot(contains('GET tecnicos/me')));
  });

  test('CA_036_01 al cerrar la sesión se olvida el rol', () async {
    final (c, _) = await _cargar(_servidor(() => jsonOk(_tecnico)));

    await c.read(sesionProvider.notifier).cerrar();

    expect(c.read(esTecnicoProvider), isFalse);
  });
}
