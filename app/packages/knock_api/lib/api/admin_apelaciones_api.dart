//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class AdminApelacionesApi {
  AdminApelacionesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// APE-01: las apelaciones de suspensión por estado (`pendiente` por omisión), de la más antigua a la más reciente, con cursor. Sin el texto de la apelación ni del reporte y sin datos de la persona. 422 con `errors.estado` si el filtro no vale.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [String] estado:
  ///   pendiente (default), aceptada or rechazada.
  ///
  /// * [String] cursor:
  ///   Opaque cursor returned as nextCursor by the previous page.
  ///
  /// * [int] limite:
  ///   Page size, 1 to 50. Defaults to 20.
  Future<Response> apiVversionAdminApelacionesGetWithHttpInfo(String version, { String? estado, String? cursor, int? limite, Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/admin/apelaciones'
      .replaceAll('{version}', version);

    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (estado != null) {
      queryParams.addAll(_queryParams('', 'estado', estado));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limite != null) {
      queryParams.addAll(_queryParams('', 'limite', limite));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// APE-01: las apelaciones de suspensión por estado (`pendiente` por omisión), de la más antigua a la más reciente, con cursor. Sin el texto de la apelación ni del reporte y sin datos de la persona. 422 con `errors.estado` si el filtro no vale.
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [String] estado:
  ///   pendiente (default), aceptada or rechazada.
  ///
  /// * [String] cursor:
  ///   Opaque cursor returned as nextCursor by the previous page.
  ///
  /// * [int] limite:
  ///   Page size, 1 to 50. Defaults to 20.
  Future<AppealQueuePage?> apiVversionAdminApelacionesGet(String version, { String? estado, String? cursor, int? limite, Future<void>? abortTrigger, }) async {
    final response = await apiVversionAdminApelacionesGetWithHttpInfo(version, estado: estado, cursor: cursor, limite: limite, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AppealQueuePage',) as AppealQueuePage;
    
    }
    return null;
  }

  /// Acepta (reactiva la cuenta) o rechaza la apelación. 404 `appeal_not_found`; 409 `appeal_already_resolved`; 403 `self_review_not_allowed`.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  ///
  /// * [AppealResolutionBody] appealResolutionBody (required):
  Future<Response> apiVversionAdminApelacionesIdResolucionPostWithHttpInfo(String id, String version, AppealResolutionBody appealResolutionBody, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/admin/apelaciones/{id}/resolucion'
      .replaceAll('{id}', id)
      .replaceAll('{version}', version);

    Object? postBody = appealResolutionBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json', 'text/json', 'application/*+json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Acepta (reactiva la cuenta) o rechaza la apelación. 404 `appeal_not_found`; 409 `appeal_already_resolved`; 403 `self_review_not_allowed`.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  ///
  /// * [AppealResolutionBody] appealResolutionBody (required):
  Future<AppealResolutionResult?> apiVversionAdminApelacionesIdResolucionPost(String id, String version, AppealResolutionBody appealResolutionBody, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionAdminApelacionesIdResolucionPostWithHttpInfo(id, version, appealResolutionBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AppealResolutionResult',) as AppealResolutionResult;
    
    }
    return null;
  }
}
