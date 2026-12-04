// KNOCK-288: al guardar el nombre de la cuenta, el perfil de técnico o un
// servicio, la moderación puede responder 422 `content_rejected`, 429
// `moderation_limit` o 503 `moderation_unavailable`. La app dice por qué no se
// guardó, en español y en inglés. Solo datos ficticios.
import 'dart:convert';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/cuenta/data/perfil_repository_api.dart';
import 'package:app/features/tecnico/data/mi_perfil_repository_api.dart';
import 'package:app/features/tecnico/data/servicios_repository_api.dart';
import 'package:app/features/tecnico/domain/servicios.dart';
import 'package:app/l10n/generado/app_localizations_en.dart';
import 'package:app/l10n/generado/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _url = 'https://api.knock.test';

http.Response _problema(int estado, String codigo) => http.Response(
  jsonEncode({'status': estado, 'code': codigo}),
  estado,
  headers: {'content-type': 'application/problem+json'},
);

/// Responde el GET del perfil y [respuesta] a la escritura.
MockClient _api(http.Response respuesta) => MockClient((r) async {
  if (r.method == 'GET') {
    return http.Response(
      jsonEncode({
        'id': 'u1',
        'nombre': 'Ana',
        'celular': '+525500000000',
        'colonia': 'Centro',
        'codigoPostal': '42500',
        'esTecnico': false,
        'estado': 'activo',
        'perfilCompleto': true,
      }),
      200,
      headers: {'content-type': 'application/json'},
    );
  }
  return respuesta;
});

/// Las tres escrituras que pasan por la moderación.
final _guardados = <String, Future<void> Function(http.Client)>{
  'nombre de la cuenta': (c) => PerfilRepositoryApi(
    transporte: c,
    url: _url,
    cerrarLocal: () async {},
  ).guardarNombre('Ana'),
  'perfil de técnico': (c) => MiPerfilRepositoryApi(
    transporte: c,
    url: _url,
  ).guardar({'descripcion': 'Plomería general'}),
  'servicio': (c) => ServiciosRepositoryApi(transporte: c, url: _url).agregar(
    const DatosDeServicio(
      nombre: 'Destapar tubería',
      detalle: '',
      precioReferencia: 300,
      oficio: 'plo',
    ),
  ),
};

void main() {
  final es = AppLocalizationsEs();
  final en = AppLocalizationsEn();

  for (final MapEntry(key: nombre, value: guardar) in _guardados.entries) {
    group('KNOCK-288 al guardar $nombre', () {
      test('422 content_rejected dice que el texto no se permite', () async {
        final fallo = await _fallo(guardar, _problema(422, 'content_rejected'));
        expect(fallo, isA<ContenidoRechazadoFailure>());
        expect(mensajeDeError(es, fallo), es.moderacionRechazadoAlGuardar);
        expect(mensajeDeError(en, fallo), en.moderacionRechazadoAlGuardar);
      });

      test('429 moderation_limit pide esperar antes de guardar', () async {
        final fallo = await _fallo(guardar, _problema(429, 'moderation_limit'));
        expect(fallo, isA<DemasiadosIntentosFailure>());
        expect(mensajeDeError(es, fallo), es.moderacionLimite);
        expect(mensajeDeError(en, fallo), en.moderacionLimite);
      });

      test('503 moderation_unavailable dice que no se pudo revisar', () async {
        final fallo = await _fallo(
          guardar,
          _problema(503, 'moderation_unavailable'),
        );
        expect(fallo, isA<ModeracionNoDisponibleFailure>());
        expect(mensajeDeError(es, fallo), es.moderacionNoDisponibleAlGuardar);
        expect(mensajeDeError(en, fallo), en.moderacionNoDisponibleAlGuardar);
      });

      test('otro 503 sigue siendo «sin servicio»', () async {
        final fallo = await _fallo(guardar, http.Response('', 503));
        expect(fallo, isA<ServicioNoDisponibleFailure>());
      });
    });
  }

  test('KNOCK-288 los textos de la solicitud no cambian (spec 015 §7)', () {
    expect(
      mensajeDeError(es, const ModeracionNoDisponibleFailure()),
      es.solicitudErrorModeracion,
    );
    expect(
      mensajeDeError(es, const ContenidoRechazadoFailure()),
      es.solicitudErrorContenidoRechazado,
    );
    expect(
      mensajeDeError(es, const DemasiadosIntentosFailure()),
      es.errorDemasiadosIntentos,
    );
  });
}

Future<Failure> _fallo(
  Future<void> Function(http.Client) guardar,
  http.Response respuesta,
) async {
  try {
    await guardar(_api(respuesta));
  } on Failure catch (f) {
    return f;
  }
  fail('se esperaba un Failure');
}
