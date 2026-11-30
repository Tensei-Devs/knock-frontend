import 'dart:convert';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/errores_api.dart';
import 'package:app/features/actividad/data/solicitud_contrato_mapper.dart';
import 'package:app/features/actividad/domain/actividad_repository.dart';
import 'package:app/features/actividad/domain/solicitud_repository.dart';
import 'package:http/http.dart' as http;
import 'package:knock_api/api.dart' as api;

/// REAL: `GET /api/v1/solicitudes` (backend 020) con el cliente generado, de
/// 20 en 20 (spec 020, D-02). No guarda nada.
class ActividadRepositoryApi implements ActividadRepository {
  const ActividadRepositoryApi({required this.transporte, required this.url});

  final http.Client transporte;
  final String url;

  static const _porPagina = 20;

  @override
  Future<PaginaDeActividad> pagina({String? cursor}) async {
    final cliente = api.ApiClient(basePath: url)..client = transporte;
    final http.Response respuesta;
    try {
      respuesta = await api.SolicitudesApi(cliente)
          .apiVversionSolicitudesGetWithHttpInfo(
            '1',
            cursor: cursor,
            limit: _porPagina,
          );
    } on Failure {
      rethrow;
    } on Exception {
      throw const ServicioNoDisponibleFailure();
    }
    if (respuesta.statusCode != 200) {
      throw mapearErrorApi(api.ApiException(respuesta.statusCode, ''));
    }
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      throw const DatosInvalidosFailure();
    }
    final p = SolicitudContratoMapper.pagina(json);
    return PaginaDeActividad(items: p.items, siguiente: p.siguiente);
  }
}

/// Sin API (demostración y pruebas): todo lo del repositorio en una página.
class ActividadDeUnaPagina implements ActividadRepository {
  const ActividadDeUnaPagina(this.solicitudes);

  final SolicitudRepository solicitudes;

  @override
  Future<PaginaDeActividad> pagina({String? cursor}) async =>
      PaginaDeActividad(items: await solicitudes.listar());
}
