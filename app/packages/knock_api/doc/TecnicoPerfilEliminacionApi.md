# knock_api.api.TecnicoPerfilEliminacionApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionTecnicosMeDelete**](TecnicoPerfilEliminacionApi.md#apivversiontecnicosmedelete) | **DELETE** /api/v{version}/tecnicos/me | 204 al quitar el perfil; 404 `not_a_technician` si la cuenta no tiene perfil (también la segunda llamada); 409 `deletion_not_allowed` con una visita en curso; 422 si falta la confirmación.


# **apiVversionTecnicosMeDelete**
> apiVversionTecnicosMeDelete(version, deleteTechnicianBody)

204 al quitar el perfil; 404 `not_a_technician` si la cuenta no tiene perfil (también la segunda llamada); 409 `deletion_not_allowed` con una visita en curso; 422 si falta la confirmación.

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = TecnicoPerfilEliminacionApi();
final version = version_example; // String | 
final deleteTechnicianBody = DeleteTechnicianBody(); // DeleteTechnicianBody | 

try {
    api_instance.apiVversionTecnicosMeDelete(version, deleteTechnicianBody);
} catch (e) {
    print('Exception when calling TecnicoPerfilEliminacionApi->apiVversionTecnicosMeDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **version** | **String**|  | 
 **deleteTechnicianBody** | [**DeleteTechnicianBody**](DeleteTechnicianBody.md)|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json, text/json, application/*+json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

