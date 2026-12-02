// Spec 018: las rutas de backend 025 contra la API falsa. Solo datos ficticios.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/verificacion/domain/consentimiento.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/verificacion_falsa.dart';

VerificacionRepository _repositorio(ApiFalsa api) {
  final c = contenedorConApi(api);
  addTearDown(c.dispose);
  return c.read(verificacionRepositoryProvider);
}

Future<CapturaCreada> _crear(VerificacionRepository r, {bool acepta = true}) =>
    r.crear(
      NivelDeVerificacion.basica,
      Consentimiento(aceptaBiometria: acepta),
      Curp.leer(curpFicticia)!,
    );

Matcher _motivo(MotivoDeVerificacion motivo) => throwsA(
  isA<VerificacionRechazadaFailure>().having((f) => f.motivo, 'motivo', motivo),
);

void main() {
  test('CA_018_02 la creación envía solo nivel, consentimiento, versión del '
      'aviso y CURP, sin Idempotency-Key', () async {
    final api = apiDeEnvio();
    final captura = await _crear(_repositorio(api));
    final p = api.peticiones.single;
    expect(p.llamadaCompleta, 'POST /api/v1/me/verificacion');
    expect(p.autorizacion, 'Bearer ${tokensA.accessToken}');
    expect(p.json, {
      'nivel': 'basica',
      'aceptaBiometria': true,
      'versionAviso': '1.2',
      'curp': curpFicticia,
    });
    expect(p.cabeceras.keys, isNot(contains('idempotency-key')));
    expect(captura.subidas.keys, [TipoDeFoto.ineFrente, TipoDeFoto.selfie]);
    expect('$captura ${captura.subidas}', isNot(contains(firmaFicticia)));
  });

  test(
    'CA_018_04 confirma cada foto y envía a revisión, con cuerpo vacío',
    () async {
      final api = apiDeEnvio();
      final r = _repositorio(api);
      await r.confirmarFoto('v-1', TipoDeFoto.ineReverso);
      await r.enviar('v-1');
      expect(api.llamadas, [
        'POST me/verificacion/v-1/fotos/ine_reverso/confirmar',
        'POST me/verificacion/v-1/enviar',
      ]);
      expect(api.peticiones.map((p) => p.cuerpo), ['', '']);
    },
  );

  test('CA_018_17 sin consentimiento no llama a la API', () async {
    final api = apiDeEnvio();
    await expectLater(
      _crear(_repositorio(api), acepta: false),
      throwsA(isA<AvisoNoAceptadoFailure>()),
    );
    expect(api.peticiones, isEmpty);
  });

  test(
    'CA_018_17 un 422 consent_required pide aceptar el aviso vigente',
    () async {
      final api = ApiFalsa((_) => conflicto('consent_required', estado: 422));
      await expectLater(
        _crear(_repositorio(api)),
        throwsA(isA<AvisoNoAceptadoFailure>()),
      );
    },
  );

  for (final (estado, codigo, motivo) in [
    (409, 'verification_under_review', MotivoDeVerificacion.enRevision),
    (409, 'curp_duplicate', MotivoDeVerificacion.curpDuplicada),
    (409, 'already_verified', MotivoDeVerificacion.yaVerificada),
    (409, 'already_fully_verified', MotivoDeVerificacion.yaCompleta),
    (409, 'deletion_scheduled', MotivoDeVerificacion.eliminacionProgramada),
    (422, 'curp_invalid', MotivoDeVerificacion.curpInvalida),
    (409, 'capture_expired', MotivoDeVerificacion.capturaVencida),
    (409, 'photo_not_uploaded', MotivoDeVerificacion.fotoNoSubida),
    (409, 'photo_already_confirmed', MotivoDeVerificacion.fotoYaConfirmada),
    (422, 'content_invalid', MotivoDeVerificacion.fotoNoValida),
    (409, 'photos_missing', MotivoDeVerificacion.faltanFotos),
    (500, 'error', MotivoDeVerificacion.servidor),
    (503, 'verification_storage_unavailable', MotivoDeVerificacion.servidor),
  ]) {
    test('CA_018_06 un $estado $codigo se distingue', () async {
      final api = ApiFalsa((_) => conflicto(codigo, estado: estado));
      await expectLater(_crear(_repositorio(api)), _motivo(motivo));
      expect(api.peticiones, hasLength(1), reason: 'no reintenta solo');
    });
  }

  for (final (estado, tipo) in [
    (404, isA<NoEncontradoFailure>()),
    (409, isA<ConflictoFailure>()),
    (422, isA<DatosRechazadosFailure>()),
    (413, isA<DatosRechazadosFailure>()),
    (401, isA<NoAutorizadoFailure>()),
  ]) {
    test('CA_018_15 un $estado sin código conocido', () async {
      final api = ApiFalsa(
        (p) => p.ruta.startsWith('auth/')
            ? http.Response('', 401)
            : http.Response('', estado),
      );
      await expectLater(_repositorio(api).enviar('v-1'), throwsA(tipo));
    });
  }

  test('CA_018_20 un fallo de red no se reintenta solo', () async {
    final api = ApiFalsa((_) => throw http.ClientException('sin red'));
    await expectLater(
      _crear(_repositorio(api)),
      throwsA(isA<ServicioNoDisponibleFailure>()),
    );
    expect(api.peticiones, hasLength(1));
  });

  test('CA_018_20 el límite de creaciones dice cuánto esperar', () async {
    final api = ApiFalsa(
      (_) => http.Response('', 429, headers: {'retry-after': '1800'}),
    );
    await expectLater(
      _crear(_repositorio(api)),
      throwsA(
        isA<DemasiadosIntentosFailure>().having(
          (f) => f.espera,
          'espera',
          const Duration(minutes: 30),
        ),
      ),
    );
    expect(api.peticiones, hasLength(1));
  });

  for (final (nombre, cuerpo) in [
    ('un enlace sin https', creadaJson(esquema: 'http')),
    ('falta el enlace de una foto', creadaJson(tipos: ['selfie'])),
    ('un tipo desconocido', creadaJson(tipos: ['pasaporte', 'selfie'])),
  ]) {
    test('CA_018_06 rechaza una creación con $nombre', () async {
      final api = ApiFalsa((_) => jsonOk(cuerpo, estado: 201));
      await expectLater(
        _crear(_repositorio(api)),
        throwsA(isA<DatosInvalidosFailure>()),
      );
    });
  }
}
