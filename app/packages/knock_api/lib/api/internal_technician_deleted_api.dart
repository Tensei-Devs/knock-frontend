//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class InternalTechnicianDeletedApi {
  InternalTechnicianDeletedApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /api/v{version}/interno/tecnicos-eliminados' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [TechnicianDeletedEventBody] technicianDeletedEventBody (required):
  Future<Response> apiVversionInternoTecnicosEliminadosPostWithHttpInfo(String version, TechnicianDeletedEventBody technicianDeletedEventBody, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/interno/tecnicos-eliminados'
      .replaceAll('{version}', version);

    Object? postBody = technicianDeletedEventBody;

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

  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [TechnicianDeletedEventBody] technicianDeletedEventBody (required):
  Future<void> apiVversionInternoTecnicosEliminadosPost(String version, TechnicianDeletedEventBody technicianDeletedEventBody, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionInternoTecnicosEliminadosPostWithHttpInfo(version, technicianDeletedEventBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
