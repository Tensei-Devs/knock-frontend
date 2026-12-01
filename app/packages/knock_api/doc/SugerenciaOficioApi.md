# knock_api.api.SugerenciaOficioApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionAsistenteSugerenciaOficioPost**](SugerenciaOficioApi.md#apivversionasistentesugerenciaoficiopost) | **POST** /api/v{version}/asistente/sugerencia-oficio | Hasta tres oficios sugeridos: `azure_vision` (modelo preentrenado de Azure más reglas) o `sinonimos` (reglas).


# **apiVversionAsistenteSugerenciaOficioPost**
> SugerenciaOficioResponse apiVversionAsistenteSugerenciaOficioPost(version, sugerenciaOficioBody)

Hasta tres oficios sugeridos: `azure_vision` (modelo preentrenado de Azure más reglas) o `sinonimos` (reglas).

### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = SugerenciaOficioApi();
final version = version_example; // String | 
final sugerenciaOficioBody = SugerenciaOficioBody(); // SugerenciaOficioBody | 

try {
    final result = api_instance.apiVversionAsistenteSugerenciaOficioPost(version, sugerenciaOficioBody);
    print(result);
} catch (e) {
    print('Exception when calling SugerenciaOficioApi->apiVversionAsistenteSugerenciaOficioPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **version** | **String**|  | 
 **sugerenciaOficioBody** | [**SugerenciaOficioBody**](SugerenciaOficioBody.md)|  | 

### Return type

[**SugerenciaOficioResponse**](SugerenciaOficioResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json, text/json, application/*+json
 - **Accept**: text/plain, application/json, text/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

