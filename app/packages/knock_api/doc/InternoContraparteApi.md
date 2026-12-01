# knock_api.api.InternoContraparteApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionInternoConversacionesConversacionIdContraparteGet**](InternoContraparteApi.md#apivversioninternoconversacionesconversacionidcontraparteget) | **GET** /api/v{version}/interno/conversaciones/{conversacionId}/contraparte | 


# **apiVversionInternoConversacionesConversacionIdContraparteGet**
> ContraparteInterna apiVversionInternoConversacionesConversacionIdContraparteGet(conversacionId, version)



### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = InternoContraparteApi();
final conversacionId = conversacionId_example; // String | 
final version = version_example; // String | 

try {
    final result = api_instance.apiVversionInternoConversacionesConversacionIdContraparteGet(conversacionId, version);
    print(result);
} catch (e) {
    print('Exception when calling InternoContraparteApi->apiVversionInternoConversacionesConversacionIdContraparteGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversacionId** | **String**|  | 
 **version** | **String**|  | 

### Return type

[**ContraparteInterna**](ContraparteInterna.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: text/plain, application/json, text/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

