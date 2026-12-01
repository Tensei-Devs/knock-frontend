//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class SugerenciaOficioApi {
  SugerenciaOficioApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Hasta tres oficios sugeridos: `azure_vision` (modelo preentrenado de Azure más reglas) o `sinonimos` (reglas).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [SugerenciaOficioBody] sugerenciaOficioBody (required):
  Future<Response> apiVversionAsistenteSugerenciaOficioPostWithHttpInfo(String version, SugerenciaOficioBody sugerenciaOficioBody, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/asistente/sugerencia-oficio'
      .replaceAll('{version}', version);

    Object? postBody = sugerenciaOficioBody;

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

  /// Hasta tres oficios sugeridos: `azure_vision` (modelo preentrenado de Azure más reglas) o `sinonimos` (reglas).
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [SugerenciaOficioBody] sugerenciaOficioBody (required):
  Future<SugerenciaOficioResponse?> apiVversionAsistenteSugerenciaOficioPost(String version, SugerenciaOficioBody sugerenciaOficioBody, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionAsistenteSugerenciaOficioPostWithHttpInfo(version, sugerenciaOficioBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SugerenciaOficioResponse',) as SugerenciaOficioResponse;
    
    }
    return null;
  }
}
