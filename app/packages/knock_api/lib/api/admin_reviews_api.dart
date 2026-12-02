//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class AdminReviewsApi {
  AdminReviewsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// OPI-01: el detalle de la opinión (incluidas las ocultas) sin quien la escribió. Cada consulta deja `OpinionConsultada` en la bandeja, que Identidad audita como `opinion_consultada` (OPI-02). 400 identificador mal formado; 404 `review_not_found`.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<Response> apiVversionAdminOpinionesIdGetWithHttpInfo(String id, String version, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/admin/opiniones/{id}'
      .replaceAll('{id}', id)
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

  /// OPI-01: el detalle de la opinión (incluidas las ocultas) sin quien la escribió. Cada consulta deja `OpinionConsultada` en la bandeja, que Identidad audita como `opinion_consultada` (OPI-02). 400 identificador mal formado; 404 `review_not_found`.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<AdminReviewDetail?> apiVversionAdminOpinionesIdGet(String id, String version, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionAdminOpinionesIdGetWithHttpInfo(id, version, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'AdminReviewDetail',) as AdminReviewDetail;
    
    }
    return null;
  }

  /// Vuelve a mostrar la opinión. Sobre una visible responde 200 sin cambios.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<Response> apiVversionAdminOpinionesIdMostrarPostWithHttpInfo(String id, String version, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/admin/opiniones/{id}/mostrar'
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

  /// Vuelve a mostrar la opinión. Sobre una visible responde 200 sin cambios.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  Future<void> apiVversionAdminOpinionesIdMostrarPost(String id, String version, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionAdminOpinionesIdMostrarPostWithHttpInfo(id, version, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Oculta la opinión con un motivo de 8 a 300 caracteres. Repetirlo responde 200 sin cambios.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  ///
  /// * [HideReviewBody] hideReviewBody (required):
  Future<Response> apiVversionAdminOpinionesIdOcultarPostWithHttpInfo(String id, String version, HideReviewBody hideReviewBody, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/admin/opiniones/{id}/ocultar'
      .replaceAll('{id}', id)
      .replaceAll('{version}', version);

    Object? postBody = hideReviewBody;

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

  /// Oculta la opinión con un motivo de 8 a 300 caracteres. Repetirlo responde 200 sin cambios.
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///
  /// * [String] version (required):
  ///
  /// * [HideReviewBody] hideReviewBody (required):
  Future<void> apiVversionAdminOpinionesIdOcultarPost(String id, String version, HideReviewBody hideReviewBody, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionAdminOpinionesIdOcultarPostWithHttpInfo(id, version, hideReviewBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
