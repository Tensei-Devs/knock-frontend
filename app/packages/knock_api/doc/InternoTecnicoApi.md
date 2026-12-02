# knock_api.api.InternoTecnicoApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionInternoTecnicosUsuarioIdEliminadoPost**](InternoTecnicoApi.md#apivversioninternotecnicosusuarioideliminadopost) | **POST** /api/v{version}/interno/tecnicos/{usuarioId}/eliminado | Responde 202 cuando las conversaciones del técnico ya están cerradas (repetirlo no cambia nada).


# **apiVversionInternoTecnicosUsuarioIdEliminadoPost**
> apiVversionInternoTecnicosUsuarioIdEliminadoPost(usuarioId, version)

Responde 202 cuando las conversaciones del técnico ya están cerradas (repetirlo no cambia nada).

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = InternoTecnicoApi();
final usuarioId = usuarioId_example; // String | 
final version = version_example; // String | 

try {
    api_instance.apiVversionInternoTecnicosUsuarioIdEliminadoPost(usuarioId, version);
} catch (e) {
    print('Exception when calling InternoTecnicoApi->apiVversionInternoTecnicosUsuarioIdEliminadoPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **usuarioId** | **String**|  | 
 **version** | **String**|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

