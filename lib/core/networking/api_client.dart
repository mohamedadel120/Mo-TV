import 'package:dio/dio.dart';

import 'package:mo_tv/core/network/api_constants.dart';

class ApiClient {
  final Dio dio;
  ApiClient(this.dio) {
    dio.options.baseUrl = ApiConstants.baseUrl;
  }
}

class HttpMethods {
  static const String get = 'GET';
  static const String post = 'POST';
  static const String put = 'PUT';
  static const String delete = 'DELETE';
}
