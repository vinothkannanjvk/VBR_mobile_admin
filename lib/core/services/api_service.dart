import 'package:get/get.dart';
import '../constants/api_constants.dart';

abstract class IApiService {
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query});
  Future<Response> postRequest(String endpoint, dynamic data);
}

class ApiService extends GetConnect implements IApiService {
  @override
  void onInit() {
    httpClient.baseUrl = ApiConstants.baseUrl;
    httpClient.timeout = const Duration(milliseconds: ApiConstants.connectTimeout);
    httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Accept'] = 'application/json';
      request.headers['Cache-Control'] = 'no-cache';
      request.headers['Pragma'] = 'no-cache';
      return request;
    });
    super.onInit();
  }

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    try {
      return await get(endpoint, query: query);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    try {
      return await post(endpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }
}

