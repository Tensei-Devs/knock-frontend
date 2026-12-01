# knock_api.api.InternalTechnicianRegisteredApi

## Load the API package
```dart
import 'package:knock_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**apiVversionInternoTecnicosRegistradosPost**](InternalTechnicianRegisteredApi.md#apivversioninternotecnicosregistradospost) | **POST** /api/v{version}/interno/tecnicos-registrados | 


# **apiVversionInternoTecnicosRegistradosPost**
> apiVversionInternoTecnicosRegistradosPost(version, technicianRegisteredEventBody)



### Example
```dart
import 'package:knock_api/api.dart';

final api_instance = InternalTechnicianRegisteredApi();
final version = version_example; // String | 
final technicianRegisteredEventBody = TechnicianRegisteredEventBody(); // TechnicianRegisteredEventBody | 

try {
    api_instance.apiVversionInternoTecnicosRegistradosPost(version, technicianRegisteredEventBody);
} catch (e) {
    print('Exception when calling InternalTechnicianRegisteredApi->apiVversionInternoTecnicosRegistradosPost: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **version** | **String**|  | 
 **technicianRegisteredEventBody** | [**TechnicianRegisteredEventBody**](TechnicianRegisteredEventBody.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json, text/json, application/*+json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

