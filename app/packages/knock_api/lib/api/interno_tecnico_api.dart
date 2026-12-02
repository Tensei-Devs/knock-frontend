//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class InternoTecnicoApi {
  InternoTecnicoApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Responde 202 cuando las conversaciones del técnico ya están cerradas (repetirlo no cambia nada).
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] usuarioId (required):
  ///
  /// * [String] version (required):
  Future<Response> apiVversionInternoTecnicosUsuarioIdEliminadoPostWithHttpInfo(String usuarioId, String version, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/interno/tecnicos/{usuarioId}/eliminado'
      .replaceAll('{usuarioId}', usuarioId)
      .replaceAll('{version}', version);

    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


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

  /// Responde 202 cuando las conversaciones del técnico ya están cerradas (repetirlo no cambia nada).
  ///
  /// Parameters:
  ///
  /// * [String] usuarioId (required):
  ///
  /// * [String] version (required):
  Future<void> apiVversionInternoTecnicosUsuarioIdEliminadoPost(String usuarioId, String version, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionInternoTecnicosUsuarioIdEliminadoPostWithHttpInfo(usuarioId, version, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
