// Spec 047, CA-16: los mensajes no tocan disco, registros ni caché. Spec 052,
// CA-10: lo mismo para los bloqueos desde el chat. Solo datos ficticios.
import 'dart:io';

import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../soporte/api_falsa.dart';

List<File> _fuentesDelChat() => [
  ...Directory('lib/features/mensajes')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart')),
  File('lib/features/maqueta/conversacion_real.dart'),
  File('lib/features/maqueta/boton_conversacion.dart'),
];

List<File> _fuentesDelBloqueoDeChat() => [
  File('lib/features/maqueta/bloqueo_de_chat_real.dart'),
  File('lib/features/reportes/presentation/bloqueos_de_chat_controller.dart'),
  File('lib/features/reportes/data/reportes_repository_api.dart'),
  File('lib/core/config/bloqueo_en_chat.dart'),
];

final _escrituraORegistro = RegExp(
  r'shared_preferences|flutter_secure_storage|path_provider|dart:io|'
  r'dart:developer|debugPrint|print\(|configureLogging|Logger\(',
);

bool _revalida(PeticionApi p) =>
    p.cabeceras.keys.any((k) => k.toLowerCase() == 'if-none-match');

/// Lee dos veces cada ruta por el transporte real de la app y devuelve lo que
/// llegó al servidor: lo que no se guarda en la caché nunca revalida. Al final
/// hace el control con una lectura que sí se guarda.
Future<List<PeticionApi>> _leerDosVeces(List<String> rutas) async {
  final api = ApiFalsa(
    (_) => jsonOk({'items': <Object?>[]}, h: {'etag': '"v1"'}),
  );
  final contenedor = ProviderContainer(
    overrides: [
      urlApiProvider.overrideWithValue(urlApiPrueba),
      transporteHttpProvider.overrideWithValue(api.transporte),
      tokensInicialesProvider.overrideWithValue(
        const TokensSesion(accessToken: 'ficticio', refreshToken: 'ficticio'),
      ),
    ],
  );
  addTearDown(contenedor.dispose);
  final transporte = contenedor.read(transporteApiProvider);
  for (final ruta in [...rutas, 'oficios']) {
    final url = Uri.parse('$urlApiPrueba/api/v1/$ruta');
    for (var vez = 0; vez < 2; vez++) {
      final respuesta = await http.Response.fromStream(
        await transporte.send(http.Request('GET', url)),
      );
      expect(respuesta.statusCode, 200);
    }
  }
  final control = api.peticiones.removeLast();
  expect(_revalida(control), isTrue, reason: 'la lectura de control revalida');
  api.peticiones.removeLast();
  return api.peticiones;
}

void main() {
  test('CA_047_16 el chat no escribe en disco ni en registros', () {
    for (final archivo in _fuentesDelChat()) {
      expect(
        _escrituraORegistro.hasMatch(archivo.readAsStringSync()),
        isFalse,
        reason: archivo.path,
      );
    }
  });

  test('CA_047_16 las conversaciones y sus mensajes no entran en la '
      'caché', () async {
    final peticiones = await _leerDosVeces([
      'conversaciones',
      'conversaciones/c1',
      'conversaciones/c1/mensajes',
    ]);
    expect(peticiones, hasLength(6));
    expect(peticiones.map(_revalida), everyElement(isFalse));
  });

  test('CA_052_10 bloquear desde el chat no escribe en disco ni en '
      'registros', () {
    for (final archivo in _fuentesDelBloqueoDeChat()) {
      expect(
        _escrituraORegistro.hasMatch(archivo.readAsStringSync()),
        isFalse,
        reason: archivo.path,
      );
    }
  });

  test('CA_052_10 las listas de bloqueos no entran en la caché', () async {
    final peticiones = await _leerDosVeces([
      'me/bloqueos',
      'me/bloqueos/conversaciones',
    ]);
    expect(peticiones, hasLength(4));
    expect(peticiones.map(_revalida), everyElement(isFalse));
  });
}
