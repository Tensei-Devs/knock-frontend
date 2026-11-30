import 'dart:convert';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/preferencias/almacen_zona.dart';
import 'package:app/core/red/con_espera_maxima.dart';
import 'package:app/core/red/enviar_json.dart';
import 'package:app/features/inicio/data/zona_mapper.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:app/features/inicio/domain/zonas_repository.dart';
import 'package:http/http.dart' as http;

/// REAL: `GET /api/v1/zonas/cp/{cp}` con caché (spec 017, R-09 y CA-09).
///
/// El catálogo por código postal no es un dato personal, así que se guarda
/// bajo `catalogo/zonas/<cp>` (la clave lleva solo el código postal, nunca
/// coordenadas ni la cuenta, D-12). Mientras lo guardado tenga menos de
/// [vigencia] no se llama al servidor; pasado ese tiempo se pregunta con
/// `If-None-Match` y un 304 renueva lo guardado sin descargarlo. Un 200 con
/// `Cache-Control: no-store` no se guarda. Pide sesión por el transporte con
/// sesión (spec 026). Pasada [espera] sin respuesta falla con
/// `ServicioNoDisponibleFailure` (CA-10).
class ZonaRepositoryApi implements ZonasRepository {
  ZonaRepositoryApi({
    required this.transporte,
    required this.url,
    required this.almacen,
    this.vigencia = const Duration(minutes: 10),
    this.espera = esperaMaximaDeZona,
    DateTime Function()? ahora,
  }) : _ahora = ahora ?? DateTime.now;

  final http.Client transporte;
  final String url;
  final AlmacenCache almacen;
  final Duration vigencia;
  final Duration espera;
  final DateTime Function() _ahora;

  @override
  Future<ResultadoZona> porCodigoPostal(String cp) async {
    // La clave sale del código: solo 5 dígitos ASCII llegan hasta aquí.
    if (!esCodigoPostalValido(cp)) throw const DatosRechazadosFailure();
    final clave = '$prefijoCacheZonas$cp';
    final ahora = _ahora();
    final guardado = await almacen.leer(clave);
    if (guardado != null && ahora.difference(guardado.guardadoEn) < vigencia) {
      final vigente = _leerGuardado(guardado);
      if (vigente != null) return vigente;
    }
    final respuesta = await conEsperaMaxima(
      enviarJson(
        transporte,
        url,
        'GET',
        'zonas/cp/$cp',
        cabeceras: {
          if (guardado?.etag != null) 'If-None-Match': guardado!.etag!,
        },
        aceptar: const {304},
      ),
      espera,
    );
    if (respuesta.estado == 304) {
      final renovado = guardado == null ? null : _leerGuardado(guardado);
      if (renovado == null) throw const DatosInvalidosFailure();
      await almacen.guardar(clave, guardado!.conFecha(ahora));
      return renovado;
    }
    final zona = ZonaMapper.zonaDesdeContrato(respuesta.json);
    if (!_prohibeGuardar(respuesta.cabeceras)) {
      await almacen.guardar(
        clave,
        EntradaCache(
          cuerpo: jsonEncode(respuesta.json),
          etag: respuesta.cabeceras['etag'],
          guardadoEn: ahora,
        ),
      );
    }
    return zona;
  }

  /// Lo guardado ya mapeado, o `null` si no sirve (se vuelve a pedir).
  ResultadoZona? _leerGuardado(EntradaCache guardado) {
    try {
      return ZonaMapper.zonaDesdeContrato(jsonDecode(guardado.cuerpo));
    } on FormatException {
      return null;
    } on DatosInvalidosFailure {
      return null;
    }
  }

  static bool _prohibeGuardar(Map<String, String> cabeceras) =>
      (cabeceras['cache-control'] ?? '').toLowerCase().contains('no-store');
}
