//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class InternoTextoApi {
  InternoTextoApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// 200 con los mensajes; 401 sin credencial válida; 403 `service_not_allowed` si el emisor no es Mercado, falta el permiso o la persona; 404 uniforme.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] conversacionId (required):
  ///
  /// * [String] version (required):
  Future<Response> apiVversionInternoConversacionesConversacionIdTextoGetWithHttpInfo(String conversacionId, String version, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/interno/conversaciones/{conversacionId}/texto'
      .replaceAll('{conversacionId}', conversacionId)
      .replaceAll('{version}', version);

    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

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

  /// 200 con los mensajes; 401 sin credencial válida; 403 `service_not_allowed` si el emisor no es Mercado, falta el permiso o la persona; 404 uniforme.
  ///
  /// Parameters:
  ///
  /// * [String] conversacionId (required):
  ///
  /// * [String] version (required):
  Future<TextoDeConversacionInterno?> apiVversionInternoConversacionesConversacionIdTextoGet(String conversacionId, String version, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionInternoConversacionesConversacionIdTextoGetWithHttpInfo(conversacionId, version, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TextoDeConversacionInterno',) as TextoDeConversacionInterno;
    
    }
    return null;
  }
}
