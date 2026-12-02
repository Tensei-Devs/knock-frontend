//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class InternalTechnicianRegisteredApi {
  InternalTechnicianRegisteredApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /api/v{version}/interno/tecnicos-registrados' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [TechnicianRegisteredEventBody] technicianRegisteredEventBody (required):
  Future<Response> apiVversionInternoTecnicosRegistradosPostWithHttpInfo(String version, TechnicianRegisteredEventBody technicianRegisteredEventBody, { Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/interno/tecnicos-registrados'
      .replaceAll('{version}', version);

    Object? postBody = technicianRegisteredEventBody;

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
  /// * [TechnicianRegisteredEventBody] technicianRegisteredEventBody (required):
  Future<void> apiVversionInternoTecnicosRegistradosPost(String version, TechnicianRegisteredEventBody technicianRegisteredEventBody, { Future<void>? abortTrigger, }) async {
    final response = await apiVversionInternoTecnicosRegistradosPostWithHttpInfo(version, technicianRegisteredEventBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
