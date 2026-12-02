# knock_api.api.AdminApelacionesApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionAdminApelacionesGet**](AdminApelacionesApi.md#apivversionadminapelacionesget) | **GET** /api/v{version}/admin/apelaciones | APE-01: las apelaciones de suspensión por estado (`pendiente` por omisión), de la más antigua a la más reciente, con cursor. Sin el texto de la apelación ni del reporte y sin datos de la persona. 422 con `errors.estado` si el filtro no vale.
[**apiVversionAdminApelacionesIdResolucionPost**](AdminApelacionesApi.md#apivversionadminapelacionesidresolucionpost) | **POST** /api/v{version}/admin/apelaciones/{id}/resolucion | Acepta (reactiva la cuenta) o rechaza la apelación. 404 `appeal_not_found`; 409 `appeal_already_resolved`; 403 `self_review_not_allowed`.


# **apiVversionAdminApelacionesGet**
> AppealQueuePage apiVversionAdminApelacionesGet(version, estado, cursor, limite)

APE-01: las apelaciones de suspensión por estado (`pendiente` por omisión), de la más antigua a la más reciente, con cursor. Sin el texto de la apelación ni del reporte y sin datos de la persona. 422 con `errors.estado` si el filtro no vale.

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = AdminApelacionesApi();
final version = version_example; // String | 
final estado = estado_example; // String | pendiente (default), aceptada or rechazada.
final cursor = cursor_example; // String | Opaque cursor returned as nextCursor by the previous page.
final limite = 56; // int | Page size, 1 to 50. Defaults to 20.

try {
    final result = api_instance.apiVversionAdminApelacionesGet(version, estado, cursor, limite);
    print(result);
} catch (e) {
    print('Exception when calling AdminApelacionesApi->apiVversionAdminApelacionesGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **version** | **String**|  | 
 **estado** | **String**| pendiente (default), aceptada or rechazada. | [optional] 
 **cursor** | **String**| Opaque cursor returned as nextCursor by the previous page. | [optional] 
 **limite** | **int**| Page size, 1 to 50. Defaults to 20. | [optional] 

### Return type

[**AppealQueuePage**](AppealQueuePage.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/plain, application/json, text/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **apiVversionAdminApelacionesIdResolucionPost**
> AppealResolutionResult apiVversionAdminApelacionesIdResolucionPost(id, version, appealResolutionBody)

Acepta (reactiva la cuenta) o rechaza la apelación. 404 `appeal_not_found`; 409 `appeal_already_resolved`; 403 `self_review_not_allowed`.

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = AdminApelacionesApi();
final id = id_example; // String | 
final version = version_example; // String | 
final appealResolutionBody = AppealResolutionBody(); // AppealResolutionBody | 

try {
    final result = api_instance.apiVversionAdminApelacionesIdResolucionPost(id, version, appealResolutionBody);
    print(result);
} catch (e) {
    print('Exception when calling AdminApelacionesApi->apiVversionAdminApelacionesIdResolucionPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **version** | **String**|  | 
 **appealResolutionBody** | [**AppealResolutionBody**](AppealResolutionBody.md)|  | 

### Return type

[**AppealResolutionResult**](AppealResolutionResult.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json, text/json, application/*+json
 - **Accept**: text/plain, application/json, text/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

