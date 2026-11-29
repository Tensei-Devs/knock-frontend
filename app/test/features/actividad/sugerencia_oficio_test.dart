// Spec 051: sugerencia de oficio a partir de la foto (backend 067, §5.1).
// Solo datos ficticios.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/actividad.dart';
import 'package:app/features/actividad/data/sugerencia_oficio_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';

SugerenciaOficioApi _repo(ApiFalsa api) =>
    SugerenciaOficioApi(transporte: api.cliente, url: urlApiPrueba);

Map<String, Object?> _respuesta({
  String estado = 'sugerido',
  String fuente = 'azure_vision',
  List<String> claves = const ['plomeria', 'electricidad'],
}) => {
  'estado': estado,
  'fuente': fuente,
  'motivoRespaldo': null,
  'sugerencias': [
    for (final c in claves)
      {'oficioClave': c, 'nombre': 'Oficio $c', 'puntaje': 0.9},
  ],
};

void main() {
  test('CA_051_04 manda archivoId, consentimiento y el texto válido', () async {
    final api = ApiFalsa((_) => jsonOk(_respuesta()));

    await _repo(api)
        .sugerir(archivoId: 'a' * 32, texto: '  Gotea la llave del baño  ');

    final p = api.peticiones.single;
    expect('$p', 'POST asistente/sugerencia-oficio');
    expect(p.json, {
      'archivoId': 'a' * 32,
      'consentimientoAnalisisFoto': true,
      'texto': 'Gotea la llave del baño',
    });
  });

  test(
    'CA_051_04 sin texto, o fuera de 8 a 500 caracteres, no lo manda',
    () async {
      for (final texto in [null, 'corto', 'x' * 501]) {
        final api = ApiFalsa((_) => jsonOk(_respuesta()));
        await _repo(api).sugerir(archivoId: 'a' * 32, texto: texto);
        expect(api.peticiones.single.json.containsKey('texto'), isFalse);
      }
    },
  );

  test(
    'CA_051_05 lee fuente y oficios en orden, hasta 3, sin puntaje',
    () async {
      final api = ApiFalsa(
        (_) => jsonOk(_respuesta(claves: ['a', 'b', 'c', 'd'])),
      );

      final s = await _repo(api).sugerir(archivoId: 'a' * 32);

      expect(s.fuente, FuenteDeSugerencia.azureVision);
      expect(s.sugerencias.map((o) => o.oficioClave), ['a', 'b', 'c']);
      expect(s.sugerencias.first.nombre, 'Oficio a');
      expect(s.haySugerencia, isTrue);
    },
  );

  test('CA_051_06 CA_051_07 las otras fuentes y sin sugerencia', () async {
    Future<SugerenciaDeOficio> con(Map<String, Object?> json) =>
        _repo(ApiFalsa((_) => jsonOk(json))).sugerir(archivoId: 'a' * 32);

    expect(
      (await con(_respuesta(fuente: 'sinonimos'))).fuente,
      FuenteDeSugerencia.sinonimos,
    );
    final nada = await con(
      _respuesta(estado: 'sin_sugerencia', fuente: 'ninguna', claves: []),
    );
    expect(nada.fuente, FuenteDeSugerencia.ninguna);
    expect(nada.haySugerencia, isFalse);
    // Un «sugerido» sin oficios tampoco se muestra como sugerencia.
    expect((await con(_respuesta(claves: []))).haySugerencia, isFalse);
  });

  test('CA_051_09 CA_051_10 cada error llega como su Failure', () async {
    Future<SugerenciaDeOficio> con(int estado, [String? code]) => _repo(
      ApiFalsa(
        (_) => code == null
            ? http.Response('', estado)
            : jsonOk({'code': code}, estado: estado),
      ),
    ).sugerir(archivoId: 'a' * 32);

    await expectLater(
      con(404, 'photo_not_found'),
      throwsA(isA<NoEncontradoFailure>()),
    );
    await expectLater(con(422), throwsA(isA<DatosRechazadosFailure>()));
    await expectLater(con(413), throwsA(isA<DatosRechazadosFailure>()));
    await expectLater(con(401), throwsA(isA<NoAutorizadoFailure>()));
  });

  test('una fuente desconocida no cumple el contrato', () async {
    final api = ApiFalsa((_) => jsonOk(_respuesta(fuente: 'otra')));

    await expectLater(
      _repo(api).sugerir(archivoId: 'a' * 32),
      throwsA(isA<DatosInvalidosFailure>()),
    );
  });
}
