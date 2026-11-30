# knock_api.api.InternoTextoApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionInternoConversacionesConversacionIdTextoGet**](InternoTextoApi.md#apivversioninternoconversacionesconversacionidtextoget) | **GET** /api/v{version}/interno/conversaciones/{conversacionId}/texto | 200 con los mensajes; 401 sin credencial válida; 403 `service_not_allowed` si el emisor no es Mercado, falta el permiso o la persona; 404 uniforme.


# **apiVversionInternoConversacionesConversacionIdTextoGet**
> TextoDeConversacionInterno apiVversionInternoConversacionesConversacionIdTextoGet(conversacionId, version)

200 con los mensajes; 401 sin credencial válida; 403 `service_not_allowed` si el emisor no es Mercado, falta el permiso o la persona; 404 uniforme.

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = InternoTextoApi();
final conversacionId = conversacionId_example; // String | 
final version = version_example; // String | 

try {
    final result = api_instance.apiVversionInternoConversacionesConversacionIdTextoGet(conversacionId, version);
    print(result);
} catch (e) {
    print('Exception when calling InternoTextoApi->apiVversionInternoConversacionesConversacionIdTextoGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversacionId** | **String**|  | 
 **version** | **String**|  | 

### Return type

[**TextoDeConversacionInterno**](TextoDeConversacionInterno.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/plain, application/json, text/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

