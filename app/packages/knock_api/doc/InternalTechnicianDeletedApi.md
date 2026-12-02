# knock_api.api.InternalTechnicianDeletedApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionInternoTecnicosEliminadosPost**](InternalTechnicianDeletedApi.md#apivversioninternotecnicoseliminadospost) | **POST** /api/v{version}/interno/tecnicos-eliminados | 


# **apiVversionInternoTecnicosEliminadosPost**
> apiVversionInternoTecnicosEliminadosPost(version, technicianDeletedEventBody)



### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = InternalTechnicianDeletedApi();
final version = version_example; // String | 
final technicianDeletedEventBody = TechnicianDeletedEventBody(); // TechnicianDeletedEventBody | 

try {
    api_instance.apiVversionInternoTecnicosEliminadosPost(version, technicianDeletedEventBody);
} catch (e) {
    print('Exception when calling InternalTechnicianDeletedApi->apiVversionInternoTecnicosEliminadosPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **version** | **String**|  | 
 **technicianDeletedEventBody** | [**TechnicianDeletedEventBody**](TechnicianDeletedEventBody.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json, text/json, application/*+json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

