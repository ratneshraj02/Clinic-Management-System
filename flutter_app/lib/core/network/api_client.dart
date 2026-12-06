import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import 'auth_interceptor.dart';
import 'error_interceptor.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  late Dio _dio;

  bool _initialized = false;

  Dio get dio {
    if (!_initialized) {
      throw StateError('ApiClient not initialized. Call init() first.');
    }

    return _dio;
  }

  void init({String? baseUrl, void Function()? onUnauthorized}) {
    if (_initialized) {
      throw StateError('ApiClient is already initialized.');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      if (kDebugMode)
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
        ),

      const AuthInterceptor(),

      ErrorInterceptor(dio: _dio, onUnauthorized: onUnauthorized),
    ]);

    _initialized = true;
  }
}
