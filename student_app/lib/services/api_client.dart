import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/api_error.dart';

class ApiClient {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const String _defaultBaseUrl =
      'https://student-mangement-system-backend-sq93.onrender.com/api/v1';

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return _defaultBaseUrl;
  }

  late final Dio _dio;
  VoidCallback? onUnauthorized;
  bool _isHandlingUnauthorized = false;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        if (error.response?.statusCode == 401 && !_isHandlingUnauthorized) {
          _isHandlingUnauthorized = true;
          onUnauthorized?.call();
          _isHandlingUnauthorized = false;
        }

        final statusCode = error.response?.statusCode;
        if (statusCode != null && statusCode >= 400) {
          final data = error.response?.data;
          if (data is Map<String, dynamic> && data.containsKey('success')) {
            handler.next(
              DioException(
                requestOptions: error.requestOptions,
                response: error.response,
                error: ApiException(ApiError.fromJson(data)),
                type: error.type,
              ),
            );
            return;
          }
        }

        handler.next(error);
      },
    ));
  }

  void setToken(String? token) {
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> download(String path, String savePath,
      {Map<String, dynamic>? queryParameters}) {
    return _dio.download(path, savePath, queryParameters: queryParameters);
  }
}
