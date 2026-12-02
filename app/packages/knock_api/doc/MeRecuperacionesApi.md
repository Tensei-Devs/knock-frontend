# knock_api.api.MeRecuperacionesApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionMeRecuperacionesIdRechazoPost**](MeRecuperacionesApi.md#apivversionmerecuperacionesidrechazopost) | **POST** /api/v{version}/me/recuperaciones/{id}/rechazo | SEL-03. La persona titular rechaza el caso desde el aviso `recuperacion_solicitada` con su sesión: 204. 401 sin sesión; 404 `recovery_not_found` si no existe o no es suyo; 409 `recovery_not_pending` si ya se ejecutó, venció o se decidió. Deja `recuperacion_rechazada_por_titular` en la auditoría del panel.


# **apiVversionMeRecuperacionesIdRechazoPost**
> apiVversionMeRecuperacionesIdRechazoPost(id, version)

SEL-03. La persona titular rechaza el caso desde el aviso `recuperacion_solicitada` con su sesión: 204. 401 sin sesión; 404 `recovery_not_found` si no existe o no es suyo; 409 `recovery_not_pending` si ya se ejecutó, venció o se decidió. Deja `recuperacion_rechazada_por_titular` en la auditoría del panel.

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = MeRecuperacionesApi();
final id = id_example; // String | 
final version = version_example; // String | 

try {
    api_instance.apiVversionMeRecuperacionesIdRechazoPost(id, version);
} catch (e) {
    print('Exception when calling MeRecuperacionesApi->apiVversionMeRecuperacionesIdRechazoPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **version** | **String**|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

