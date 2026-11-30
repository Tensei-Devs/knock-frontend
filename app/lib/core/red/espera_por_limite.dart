import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/errores_api.dart';
import 'package:http/http.dart' as http;

/// Transporte que obedece `Retry-After` de las respuestas 429 (spec 009, R-09).
///
/// Al recibir un 429 anota hasta cuándo esperar y lanza
/// [DemasiadosIntentosFailure] con ese tiempo. Mientras dure la espera, las
/// llamadas nuevas fallan igual **sin salir a la red**. No reintenta nada por
/// sí mismo: quien llama decide cuándo volver a intentar.
///
/// Un 429 de `/asistente/*` (límite de IA) hace esperar solo a esas rutas: el
/// flujo manual sigue disponible (spec 042, D-04; spec 051, CA-09). Un 429 de
/// cualquier otra ruta detiene todas, también las del asistente.
class ClienteConEspera extends http.BaseClient {
  ClienteConEspera(
    this._interno, {
    DateTime Function()? ahora,
    this.esperaPorOmision = const Duration(seconds: 30),
    this.esperaMaxima = const Duration(hours: 1),
  }) : _ahora = ahora ?? DateTime.now;

  final http.Client _interno;
  final DateTime Function() _ahora;

  /// Espera si el 429 no trae un `Retry-After` válido.
  final Duration esperaPorOmision;

  /// Tope para que un valor absurdo del servidor no deje la app bloqueada.
  final Duration esperaMaxima;

  ({DateTime hasta, String? codigo})? _todas;
  ({DateTime hasta, String? codigo})? _asistente;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final esDelAsistente = request.url.pathSegments.contains('asistente');
    _fallarSiEspera(_todas);
    if (esDelAsistente) _fallarSiEspera(_asistente);
    final respuesta = await _interno.send(request);
    if (respuesta.statusCode != 429) return respuesta;
    // Del cuerpo del 429 solo se lee `code`; el resto se descarta.
    final codigo = codigoDeProblema(
      utf8.decode(await respuesta.stream.toBytes(), allowMalformed: true),
    );
    final espera = _leerEspera(respuesta.headers['retry-after']);
    final limite = (hasta: _ahora().add(espera), codigo: codigo);
    if (esDelAsistente) {
      _asistente = limite;
    } else {
      _todas = limite;
    }
    throw DemasiadosIntentosFailure(espera: espera, codigo: codigo);
  }

  /// Falla sin salir a la red mientras no pase la espera de [limite].
  void _fallarSiEspera(({DateTime hasta, String? codigo})? limite) {
    if (limite == null) return;
    final resto = limite.hasta.difference(_ahora());
    if (resto <= Duration.zero) return;
    throw DemasiadosIntentosFailure(espera: resto, codigo: limite.codigo);
  }

  Duration _leerEspera(String? valor) {
    Duration? espera;
    final texto = valor?.trim();
    if (texto != null && texto.isNotEmpty) {
      final segundos = int.tryParse(texto);
      if (segundos != null) {
        espera = Duration(seconds: segundos);
      } else {
        try {
          espera = HttpDate.parse(texto).difference(_ahora().toUtc());
        } on Exception {
          espera = null;
        }
      }
    }
    if (espera == null || espera <= Duration.zero) return esperaPorOmision;
    return espera > esperaMaxima ? esperaMaxima : espera;
  }

  @override
  void close() => _interno.close();
}
