import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:mo_tv/core/networking/api_client.dart';

abstract class BaseService {
  final ApiClient apiClient;
  BaseService(this.apiClient);

  Future<T> handleDirectApiRequest<T>({
    required String httpMethod,
    required String endPoint,
    required T Function(dynamic json) fromJson,
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('API Request: $httpMethod $endPoint | queryParameters: $queryParameters');
      }
      final Response response;
      switch (httpMethod) {
        case HttpMethods.get:
          response = await apiClient.dio.get(endPoint, queryParameters: queryParameters);
          break;
        case HttpMethods.post:
          response = await apiClient.dio.post(endPoint, data: data, queryParameters: queryParameters);
          break;
        case HttpMethods.put:
          response = await apiClient.dio.put(endPoint, data: data, queryParameters: queryParameters);
          break;
        case HttpMethods.delete:
          response = await apiClient.dio.delete(endPoint, data: data, queryParameters: queryParameters);
          break;
        default:
          throw Exception('HTTP method $httpMethod not supported');
      }
      if (kDebugMode) {
        debugPrint('API Response: $httpMethod $endPoint | status: ${response.statusCode}');
      }
      return fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Dio network error');
    } catch (e) {
      rethrow;
    }
  }
}
