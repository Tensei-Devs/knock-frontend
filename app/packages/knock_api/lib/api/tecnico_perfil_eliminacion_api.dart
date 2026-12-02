//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;


class TecnicoPerfilEliminacionApi {
  TecnicoPerfilEliminacionApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// 204 al quitar el perfil; 404 `not_a_technician` si la cuenta no tiene perfil (también la segunda llamada); 409 `deletion_not_allowed` con una visita en curso; 422 si falta la confirmación.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [DeleteTechnicianBody] deleteTechnicianBody:
  Future<Response> apiVversionTecnicosMeDeleteWithHttpInfo(String version, { DeleteTechnicianBody? deleteTechnicianBody, Future<void>? abortTrigger, }) async {
    final path = r'/api/v{version}/tecnicos/me'
      .replaceAll('{version}', version);

    Object? postBody = deleteTechnicianBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json', 'text/json', 'application/*+json'];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// 204 al quitar el perfil; 404 `not_a_technician` si la cuenta no tiene perfil (también la segunda llamada); 409 `deletion_not_allowed` con una visita en curso; 422 si falta la confirmación.
  ///
  /// Parameters:
  ///
  /// * [String] version (required):
  ///
  /// * [DeleteTechnicianBody] deleteTechnicianBody:
  Future<void> apiVversionTecnicosMeDelete(String version, { DeleteTechnicianBody? deleteTechnicianBody, Future<void>? abortTrigger, }) async {
    final response = await apiVversionTecnicosMeDeleteWithHttpInfo(version, deleteTechnicianBody: deleteTechnicianBody, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
