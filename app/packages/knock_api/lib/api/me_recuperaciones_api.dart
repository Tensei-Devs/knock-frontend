//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class MeRecuperacionesApi {
  MeRecuperacionesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// SEL-03. La persona titular rechaza el caso desde el aviso `recuperacion_solicitada` con su sesión: 204. 401 sin sesión; 404 `recovery_not_found` si no existe o no es suyo; 409 `recovery_not_pending` si ya se ejecutó, venció o se decidió. Deja `recuperacion_rechazada_por_titular` en la auditoría del panel.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<Response> apiVversionMeRecuperacionesIdRechazoPostWithHttpInfo(String id, String version, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/me/recuperaciones/{id}/rechazo'
      .replaceAll('{id}', id)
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

  /// SEL-03. La persona titular rechaza el caso desde el aviso `recuperacion_solicitada` con su sesión: 204. 401 sin sesión; 404 `recovery_not_found` si no existe o no es suyo; 409 `recovery_not_pending` si ya se ejecutó, venció o se decidió. Deja `recuperacion_rechazada_por_titular` en la auditoría del panel.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<void> apiVversionMeRecuperacionesIdRechazoPost(String id, String version, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionMeRecuperacionesIdRechazoPostWithHttpInfo(id, version, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
