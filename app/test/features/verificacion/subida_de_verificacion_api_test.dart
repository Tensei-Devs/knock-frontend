import 'dart:typed_data';

import 'package:app/core/errores/failure.dart';
import 'package:app/features/verificacion/data/subida_de_verificacion_api.dart';
import 'package:app/features/verificacion/data/verificacion_mapper.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/verificacion_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../soporte/verificacion_falsa.dart';

final _foto = FotoDeVerificacion(
  tipo: TipoDeFoto.selfie,
  bytes: Uint8List.fromList([1, 2, 3]),
);

Subida _destino() => capturaDelContrato(
  creadaJson(),
  NivelDeVerificacion.basica,
).subidas[TipoDeFoto.selfie]!;

Matcher get _capturaVencida => isA<VerificacionRechazadaFailure>().having(
  (f) => f.motivo,
  'motivo',
  MotivoDeVerificacion.capturaVencida,
);

void main() {
  test(
    'CA_018_04 el PUT lleva los encabezados del servidor, sin sesión',
    () async {
      late http.Request enviada;
      final subida = SubidaDeVerificacionApi(
        almacenamiento: MockClient((peticion) async {
          enviada = peticion;
          return http.Response('', 201);
        }),
      );

      await subida.subir(_destino(), _foto);

      expect(enviada.method, 'PUT');
      expect(enviada.url, _destino().url);
      expect(enviada.followRedirects, isFalse);
      expect(enviada.bodyBytes, _foto.bytes);
      expect(enviada.headers['x-ms-blob-type'], 'BlockBlob');
      expect(enviada.headers['content-type'], 'image/jpeg');
      expect(enviada.headers.keys, isNot(contains('authorization')));
    },
  );

  test('CA_018_04 sin encabezados el contrato no se acepta', () {
    final json = creadaJson();
    for (final foto in json['fotos']! as List<Object?>) {
      (foto! as Map<String, Object?>).remove('encabezados');
    }

    expect(
      () => capturaDelContrato(json, NivelDeVerificacion.basica),
      throwsA(isA<DatosInvalidosFailure>()),
    );
  });

  for (final estado in [302, 400, 403, 404]) {
    test('CA_018_06 el almacenamiento rechaza con $estado', () {
      final subida = SubidaDeVerificacionApi(
        almacenamiento: MockClient((_) async => http.Response('', estado)),
      );

      expect(subida.subir(_destino(), _foto), throwsA(_capturaVencida));
    });
  }

  test('CA_018_24 una falla del almacenamiento o de red se puede repetir', () {
    final transportes = [
      MockClient((_) async => http.Response('', 503)),
      MockClient((p) async => throw http.ClientException('sin red', p.url)),
    ];

    for (final transporte in transportes) {
      expect(
        SubidaDeVerificacionApi(almacenamiento: transporte)
            .subir(_destino(), _foto),
        throwsA(isA<ServicioNoDisponibleFailure>()),
      );
    }
  });

  test('CA_018_04 la app trae la subida real', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);

    expect(
      c.read(subidaDeVerificacionProvider),
      isA<SubidaDeVerificacionApi>(),
    );
  });
}
