// Spec 018: el envío completo contra la API falsa. La subida al almacenamiento
// es un doble (la real se prueba aparte). Solo datos ficticios.
import 'dart:async';

import 'package:app/core/config/envio_de_verificacion.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/verificacion_falsa.dart';

EstadoDeEnvio _estado(ProviderContainer c) =>
    c.read(envioDeVerificacionControllerProvider);

EnvioDeVerificacionController _envio(ProviderContainer c) =>
    c.read(envioDeVerificacionControllerProvider.notifier);

MotivoDeVerificacion? _motivo(ProviderContainer c) =>
    switch (_estado(c).error) {
      VerificacionRechazadaFailure(:final motivo) => motivo,
      _ => null,
    };

/// Consiente, toma las fotos y deja el envío listo en la revisión.
Future<({ProviderContainer c, SubidaFalsa subida, FotosFalsas fotos})> _listo(
  ApiFalsa api, [
  NivelDeVerificacion nivel = NivelDeVerificacion.basica,
]) async {
  final m = montarEnvio(api);
  addTearDown(m.c.dispose);
  consentir(m.c, nivel);
  await tomarTodas(m.c);
  return m;
}

int _creaciones(ApiFalsa api) =>
    api.llamadas.where((l) => l == 'POST me/verificacion').length;

/// Falla solo la primera vez que llega [llamada].
ApiFalsa _fallaUnaVez(String llamada, http.Response Function() respuesta) {
  var pendiente = true;
  return apiDeEnvio((p) {
    if (!pendiente || '$p' != llamada) return null;
    pendiente = false;
    return respuesta();
  });
}

const _crear = 'POST me/verificacion';
const _confirmarIne = 'POST me/verificacion/v-1/fotos/ine_frente/confirmar';
const _confirmarSelfie = 'POST me/verificacion/v-1/fotos/selfie/confirmar';
const _enviar = 'POST me/verificacion/v-1/enviar';

void main() {
  for (final (nivel, tipos) in [
    (NivelDeVerificacion.basica, ['ine_frente', 'selfie']),
    (NivelDeVerificacion.completa, ['ine_frente', 'ine_reverso', 'selfie']),
  ]) {
    test(
      'CA_018_04 nivel ${nivel.codigo}: crea, sube, confirma cada foto y envía',
      () async {
        final api = apiDeEnvio();
        final m = await _listo(api, nivel);
        await _envio(m.c).enviar();
        expect(_estado(m.c).paso, PasoDeEnvio.enviada);
        expect(_estado(m.c).fotos, isEmpty);
        expect(m.subida.subidas.map((t) => t.codigo), tipos);
        expect(api.llamadas, [
          _crear,
          for (final t in tipos) 'POST me/verificacion/v-1/fotos/$t/confirmar',
          _enviar,
        ]);
      },
    );
  }

  test('CA_018_20 dos toques en Enviar crean una sola verificación', () async {
    final api = apiDeEnvio();
    final m = await _listo(api);
    await Future.wait([_envio(m.c).enviar(), _envio(m.c).enviar()]);
    expect(_creaciones(api), 1);
  });

  test('CA_018_01 sin casilla no hay datos para continuar ni cámara', () async {
    final api = apiDeEnvio();
    final m = montarEnvio(api);
    addTearDown(m.c.dispose);
    m.c.listen(consentimientoControllerProvider, (_, _) {});
    final consentimiento = m.c.read(consentimientoControllerProvider.notifier);
    expect(m.c.read(consentimientoControllerProvider).aceptado, isFalse);
    expect(consentimiento.validar(curpFicticia), isNull);
    await _envio(m.c).tomarFoto();
    await _envio(m.c).enviar();
    expect(m.fotos.pedidas, isEmpty);
    expect(api.peticiones, isEmpty);
  });

  test('CA_018_22 una CURP mal formada no continúa ni llama a la API', () {
    final api = apiDeEnvio();
    final m = montarEnvio(api);
    addTearDown(m.c.dispose);
    m.c.listen(consentimientoControllerProvider, (_, _) {});
    final consentimiento = m.c.read(consentimientoControllerProvider.notifier)
      ..marcar(aceptado: true);
    expect(consentimiento.validar('XEXX0101'), isNull);
    expect(m.c.read(consentimientoControllerProvider).curpInvalida, isTrue);
    expect(api.peticiones, isEmpty);
  });

  test('CA_018_03 una foto rechazada no borra las anteriores', () async {
    final m = montarEnvio(apiDeEnvio());
    addTearDown(m.c.dispose);
    consentir(m.c);
    await _envio(m.c).tomarFoto();
    m.fotos.resultados.addAll([
      const FotoNoAceptada(CodigoDeRevision.borrosa),
      const SinCamara(),
      const CapturaCancelada(),
    ]);
    await _envio(m.c).tomarFoto();
    expect(_estado(m.c).rechazo, CodigoDeRevision.borrosa);
    await _envio(m.c).tomarFoto();
    expect(_estado(m.c).sinCamara, isTrue);
    await _envio(m.c).tomarFoto();
    expect(_estado(m.c).fotos.keys, [TipoDeFoto.ineFrente]);
    expect(_estado(m.c).actual, TipoDeFoto.selfie);
  });

  for (final (codigo, motivo) in [
    ('verification_under_review', MotivoDeVerificacion.enRevision),
    ('already_verified', MotivoDeVerificacion.yaVerificada),
    ('already_fully_verified', MotivoDeVerificacion.yaCompleta),
    ('deletion_scheduled', MotivoDeVerificacion.eliminacionProgramada),
  ]) {
    final caso = codigo == 'deletion_scheduled' ? 'CA_018_25' : 'CA_018_05';
    test('$caso $codigo cierra el envío sin crear otra', () async {
      final api = apiDeEnvio((p) => '$p' == _crear ? conflicto(codigo) : null);
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.cerrado);
      expect(_estado(m.c).fotos, isEmpty);
      expect(_motivo(m.c), motivo);
      await _envio(m.c).enviar();
      expect(api.llamadas, [_crear]);
    });
  }

  test(
    'CA_018_07 la CURP duplicada vuelve al paso 1 y ya no se conserva',
    () async {
      final api = apiDeEnvio(
        (p) => '$p' == _crear ? conflicto('curp_duplicate') : null,
      );
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
      expect(_motivo(m.c), MotivoDeVerificacion.curpDuplicada);
      await _envio(m.c).enviar();
      expect(api.llamadas, [_crear]);
    },
  );

  test('CA_018_06 una captura vencida se descarta y la siguiente es una creación nueva', () async {
    final api = _fallaUnaVez(_confirmarIne, () => conflicto('capture_expired'));
    final m = await _listo(api);
    await _envio(m.c).enviar();
    expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
    expect(_estado(m.c).fotos, isEmpty);
    expect(_motivo(m.c), MotivoDeVerificacion.capturaVencida);
    consentir(m.c);
    await tomarTodas(m.c);
    await _envio(m.c).enviar();
    expect(_creaciones(api), 2);
    expect(api.llamadas.last, 'POST me/verificacion/v-2/enviar');
  });

  test(
    'CA_018_06 un enlace que el almacenamiento rechaza descarta la captura',
    () async {
      final m = await _listo(apiDeEnvio());
      m.subida.fallos.add(
        const VerificacionRechazadaFailure(MotivoDeVerificacion.capturaVencida),
      );
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
      expect(_estado(m.c).fotos, isEmpty);
    },
  );

  test(
    'CA_018_20 sin red al crear, Reintentar crea una nueva y no reintenta solo',
    () async {
      var sinRed = true;
      final api = apiDeEnvio((p) {
        if (sinRed) throw http.ClientException('sin red');
        return null;
      });
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(api.llamadas, [_crear]);
      expect(_estado(m.c).paso, PasoDeEnvio.revision);
      expect(_estado(m.c).error, isA<ServicioNoDisponibleFailure>());
      sinRed = false;
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.enviada);
      expect(_creaciones(api), 2);
    },
  );

  for (final (nombre, respuesta) in [
    ('429', () => http.Response('', 429, headers: {'retry-after': '90'})),
    (
      '503 sin almacenamiento',
      () => conflicto('verification_storage_unavailable', estado: 503),
    ),
  ]) {
    test(
      'CA_018_15 $nombre al crear: un intento, vuelve al paso 1 y descarta la CURP',
      () async {
        final api = apiDeEnvio((p) => '$p' == _crear ? respuesta() : null);
        final m = await _listo(api);
        await _envio(m.c).enviar();
        expect(api.llamadas, [_crear]);
        expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
        expect(_estado(m.c).error, isNotNull);
        expect(_estado(m.c).fotos, hasLength(2), reason: 'siguen en memoria');
      },
    );
  }

  test(
    'CA_018_15 un 503 al confirmar reintenta sin crear ni volver a subir',
    () async {
      final api = _fallaUnaVez(
        _confirmarSelfie,
        () => conflicto('verification_storage_unavailable', estado: 503),
      );
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_motivo(m.c), MotivoDeVerificacion.servidor);
      expect(_estado(m.c).paso, PasoDeEnvio.revision);
      expect(_estado(m.c).confirmadas, {TipoDeFoto.ineFrente});
      _envio(m.c).repetir(TipoDeFoto.ineFrente);
      expect(_estado(m.c).fotos, hasLength(2), reason: 'ya está cifrada');
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.enviada);
      expect(_creaciones(api), 1);
      expect(m.subida.subidas, [TipoDeFoto.ineFrente, TipoDeFoto.selfie]);
    },
  );

  test(
    'CA_018_24 photo_not_uploaded vuelve a subir esa foto una sola vez',
    () async {
      final api = _fallaUnaVez(
        _confirmarIne,
        () => conflicto('photo_not_uploaded'),
      );
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.enviada);
      expect(
        m.subida.subidas.where((t) => t == TipoDeFoto.ineFrente),
        hasLength(2),
      );
      expect(_creaciones(api), 1);
    },
  );

  test('CA_018_24 si sigue sin llegar no hace un bucle', () async {
    final api = apiDeEnvio(
      (p) => '$p' == _confirmarIne ? conflicto('photo_not_uploaded') : null,
    );
    final m = await _listo(api);
    await _envio(m.c).enviar();
    expect(api.llamadas.where((l) => l == _confirmarIne), hasLength(2));
    expect(_motivo(m.c), MotivoDeVerificacion.fotoNoSubida);
  });

  test('CA_018_24 photo_already_confirmed cuenta como lista', () async {
    final api = _fallaUnaVez(
      _confirmarIne,
      () => conflicto('photo_already_confirmed'),
    );
    final m = await _listo(api);
    await _envio(m.c).enviar();
    expect(_estado(m.c).paso, PasoDeEnvio.enviada);
    expect(_creaciones(api), 1);
  });

  test(
    'CA_018_21 content_invalid pide repetir solo esa foto, sin crear otra',
    () async {
      final api = _fallaUnaVez(
        _confirmarSelfie,
        () => conflicto('content_invalid', estado: 422),
      );
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.captura);
      expect(_estado(m.c).actual, TipoDeFoto.selfie);
      expect(_estado(m.c).fotos.keys, [TipoDeFoto.ineFrente]);
      await tomarTodas(m.c);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.enviada);
      expect(_creaciones(api), 1);
      expect(api.llamadas.where((l) => l == _confirmarIne), hasLength(1));
    },
  );

  test(
    'CA_018_24 photos_missing vuelve a la foto que el servidor no tiene',
    () async {
      var pendiente = true;
      final api = apiDeEnvio((p) {
        if ('$p' == 'GET me/verificacion') {
          return jsonOk(
            estadoJson(
              'en_captura',
              fotos: {'ine_frente': 'cifrada', 'selfie': 'pendiente'},
            ),
          );
        }
        if ('$p' != _enviar || !pendiente) return null;
        pendiente = false;
        return conflicto('photos_missing');
      });
      final m = await _listo(api);
      await _envio(m.c).enviar();
      expect(_estado(m.c).actual, TipoDeFoto.selfie);
      await tomarTodas(m.c);
      await _envio(m.c).enviar();
      expect(_estado(m.c).paso, PasoDeEnvio.enviada);
      expect(_creaciones(api), 1);
      expect(m.subida.subidas.last, TipoDeFoto.selfie);
    },
  );

  test(
    'CA_018_19 al abandonar se borran las copias y no queda estado',
    () async {
      final m = montarEnvio(apiDeEnvio());
      addTearDown(m.c.dispose);
      final pantalla = m.c.listen(
        envioDeVerificacionControllerProvider,
        (_, _) {},
      );
      consentir(m.c);
      await tomarTodas(m.c);
      pantalla.close();
      m.c.invalidate(envioDeVerificacionControllerProvider);
      await m.c.pump();
      expect(m.fotos.borrados, greaterThan(0));
      expect(_estado(m.c).fotos, isEmpty);
      expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
    },
  );

  test('CA_018_19 al cerrar sesión se descarta todo y la cámara en curso no deja nada', () async {
    final api = apiDeEnvio();
    final m = await _listo(api);
    _envio(m.c).repetir(TipoDeFoto.selfie);
    m.fotos.espera = Completer<void>();
    final tomando = _envio(m.c).tomarFoto();
    await m.c.read(sesionProvider.notifier).cerrar();
    await m.c.pump();
    m.fotos.espera!.complete();
    await tomando;
    expect(_estado(m.c).fotos, isEmpty);
    expect(_estado(m.c).paso, PasoDeEnvio.consentimiento);
    expect(m.fotos.borrados, greaterThan(0));
    await _envio(m.c).enviar();
    expect(
      api.peticiones.where(
        (p) => p.metodo == 'POST' && p.ruta.startsWith('me/'),
      ),
      isEmpty,
    );
  });

  test(
    'CA_018_01 con el interruptor apagado o sin subida no se llama a nada',
    () {
      for (final extra in [false, true]) {
        final api = apiDeEnvio();
        // Sin subida o, con ella, con el interruptor apagado.
        final c = contenedorConApi(
          api,
          extra: [
            envioDeVerificacionActivoProvider.overrideWithValue(extra),
            if (extra) subidaDeVerificacionProvider.overrideWithValue(null),
          ],
        );
        addTearDown(c.dispose);
        c.listen(envioDeVerificacionControllerProvider, (_, _) {});
        expect(
          c.read(envioDeVerificacionDisponibleProvider),
          isFalse,
          reason: '$extra',
        );
        consentir(c);
        expect(_estado(c).paso, PasoDeEnvio.consentimiento);
        expect(api.peticiones, isEmpty);
      }
    },
  );
}
