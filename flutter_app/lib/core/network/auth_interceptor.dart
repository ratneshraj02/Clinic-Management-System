import 'package:dio/dio.dart';

import '../utils/storage_service.dart';

/// Attaches the stored JWT to every outgoing request.
class AuthInterceptor extends Interceptor {
  const AuthInterceptor();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final skipAuth = options.extra['skipAuth'] == true;

      if (skipAuth) {
        return handler.next(options);
      }

      final token = StorageService.instance.getToken();

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (e) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: e,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }
}
