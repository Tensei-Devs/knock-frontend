import 'dart:convert';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/red/contrato_json.dart';
import 'package:app/core/red/errores_api.dart';
import 'package:app/features/asistente/domain/asistente.dart';
import 'package:http/http.dart' as http;
import 'package:knock_api/api.dart' as api;

/// Una llamada del cliente generado, antes de leer la respuesta.
typedef _Llamada = Future<http.Response> Function(api.AsistenteApi cliente);

/// REAL: `/api/v1/asistente/*` (backend 052) con el cliente generado. Va por el
/// transporte con sesión (un 401 la cierra). No registra textos de la persona
/// ni de las respuestas.
class AsistenteRepositoryApi implements AsistenteRepository {
  const AsistenteRepositoryApi({
    required this.transporte,
    required this.url,
    required this.cache,
  });

  final http.Client transporte;
  final String url;

  /// Solo para la última copia del rango de precio (CA-13); se borra al cerrar
  /// la sesión.
  final AlmacenCache cache;

  @override
  Future<TurnoAsistente> turno(String mensaje) async {
    final m = await _pedir(
      (c) => c.apiVversionAsistenteConversacionesPostWithHttpInfo(
        versionApi,
        api.TurnoBody(mensaje: mensaje, foto: null, contexto: null),
      ),
    );
    return TurnoAsistente(
      categoria: textoObligatorio(m['categoria']),
      mensaje: textoObligatorio(m['mensaje']),
      pideFoto: booleanoObligatorio(m['pideFoto']),
      seguridad: textoOpcional(m['seguridad']),
      deIa: _deIa(m),
    );
  }

  @override
  Future<ResumenChat> resumir(String conversacionId) async {
    final m = await _pedir(
      (c) => c.apiVversionAsistenteResumenChatPostWithHttpInfo(
        versionApi,
        api.ConversacionBody(conversacionId: conversacionId),
      ),
    );
    return ResumenChat(
      sabe: _textos(m['sabe']),
      porConfirmar: _textos(m['porConfirmar']),
      queLlevar: _textos(m['queLlevar']),
      deIa: _deIa(m),
    );
  }

  @override
  Future<BorradorCotizacionIa> borrador(String conversacionId) async {
    final m = await _pedir(
      (c) => c.apiVversionAsistenteBorradorCotizacionPostWithHttpInfo(
        versionApi,
        api.ConversacionBody(conversacionId: conversacionId),
      ),
    );
    return BorradorCotizacionIa(
      precioSugerido: _numero(m['precioSugerido']),
      tiempoEstimado: textoObligatorio(m['tiempoEstimado']),
      dia: textoObligatorio(m['dia']),
      nota: textoObligatorio(m['nota']),
      explicacion: textoObligatorio(m['explicacion']),
      deIa: _deIa(m),
    );
  }

  @override
  Future<RangoPrecio?> rango(String oficio, String tipoTrabajo) async {
    final clave = 'catalogo/rango-precio/$oficio/$tipoTrabajo';
    try {
      final json = await _enviar(
        (c) => c.apiVversionAsistenteRangoPrecioGetWithHttpInfo(
          versionApi,
          oficio: oficio,
          tipoTrabajo: tipoTrabajo,
        ),
        sinDatosCon404: true,
      );
      if (json == null) return null;
      final rango = _rango(json);
      await cache.guardar(
        clave,
        EntradaCache(cuerpo: jsonEncode(json), guardadoEn: DateTime.now()),
      );
      return rango;
    } on ServicioNoDisponibleFailure {
      final copia = await cache.leer(clave);
      if (copia == null) rethrow;
      return _rango(jsonDecode(copia.cuerpo), copiaDel: copia.guardadoEn);
    }
  }

  @override
  Future<Bitacora?> bitacora(String solicitudId) async {
    final json = await _enviar(
      (c) => c.apiVversionAsistenteBitacoraSolicitudIdGetWithHttpInfo(
        Uri.encodeComponent(solicitudId),
        versionApi,
      ),
      sinDatosCon404: true,
    );
    return json == null ? null : _bitacora(objetoDelContrato(json));
  }

  @override
  Future<Bitacora> guardarBitacora(String solicitudId, Bitacora b) async =>
      _bitacora(
        await _pedir(
          (c) => c.apiVversionAsistenteBitacoraSolicitudIdPutWithHttpInfo(
            Uri.encodeComponent(solicitudId),
            versionApi,
            api.BitacoraBody(
              sabe: b.sabe,
              porConfirmar: b.porConfirmar,
              queLlevar: b.queLlevar,
            ),
          ),
        ),
      );

  Future<Map<Object?, Object?>> _pedir(_Llamada llamada) async =>
      objetoDelContrato(await _enviar(llamada));

  /// El cuerpo JSON de una respuesta correcta; `null` si es un 404 que aquí
  /// significa «sin datos». Un 503 es «sin recurso de IA» (backend 052, CA-29),
  /// no falta de conexión. La respuesta se lee aquí, y no con los modelos
  /// generados, para rechazar lo que no cumple el contrato.
  Future<Object?> _enviar(_Llamada llamada, {bool sinDatosCon404 = false}) =>
      llamarApi(() async {
        final base = normalizarUrlApi(url);
        if (base == null) throw const ApiNoConfiguradaFailure();
        final cliente = api.ApiClient(basePath: base)..client = transporte;
        final r = await llamada(api.AsistenteApi(cliente));
        final estado = r.statusCode;
        if (estado == 503) throw const AsistenteNoDisponibleFailure();
        if (estado == 404 && sinDatosCon404) return null;
        if (estado == 304) throw const DatosInvalidosFailure();
        if (estado < 200 || estado > 299) {
          throw mapearErrorApi(api.ApiException(estado, r.body));
        }
        try {
          return jsonDecode(utf8.decode(r.bodyBytes)) as Object?;
        } on FormatException {
          throw const DatosInvalidosFailure();
        }
      });

  static bool _deIa(Map<Object?, Object?> m) =>
      textoObligatorio(m['origen']) == 'proveedor' &&
      booleanoObligatorio(m['generadoPorIa']);

  static List<String> _textos(Object? valor) => [
    for (final t in listaDelContrato(valor)) textoObligatorio(t),
  ];

  static num _numero(Object? valor) =>
      num.tryParse('$valor') ?? (throw const DatosInvalidosFailure());

  static RangoPrecio _rango(Object? json, {DateTime? copiaDel}) {
    final m = objetoDelContrato(json);
    return RangoPrecio(
      minimo: _numero(m['minimo']),
      maximo: _numero(m['maximo']),
      muestras: _numero(m['muestras']).toInt(),
      fuente: textoObligatorio(m['fuente']),
      copiaDel: copiaDel,
    );
  }

  static Bitacora _bitacora(Map<Object?, Object?> m) {
    final actualizadaEn = fechaHoraObligatoria(m['actualizadaEn']);
    final [sabe, porConfirmar, queLlevar] = [
      for (final campo in const ['sabe', 'porConfirmar', 'queLlevar'])
        _textos(m[campo]),
    ];
    return Bitacora(
      sabe: sabe,
      porConfirmar: porConfirmar,
      queLlevar: queLlevar,
      actualizadaEn: actualizadaEn,
    );
  }
}
