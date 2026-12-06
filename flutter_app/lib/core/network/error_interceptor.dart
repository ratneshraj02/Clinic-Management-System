import 'package:dio/dio.dart';

import '../utils/storage_service.dart';
import 'api_exception.dart';

/// Converts Dio failures into a readable [ApiException] and clears the session
/// when the server rejects the stored token.
class ErrorInterceptor extends Interceptor {
  final Dio dio;
  final void Function()? onUnauthorized;

  bool _logoutTriggered = false;

  ErrorInterceptor({required this.dio, this.onUnauthorized});

  Future<void> _logout() async {
    if (_logoutTriggered) return;

    _logoutTriggered = true;

    await StorageService.instance.clear();

    onUnauthorized?.call();
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;

    final isUnauthorized = err.response?.statusCode == 401;

    final skipAuth = request.extra['skipAuth'] == true;

    if (isUnauthorized && !skipAuth) {
      await _logout();
    }

    final apiException = _mapError(err);

    handler.next(
      DioException(
        requestOptions: request,
        response: err.response,
        type: err.type,
        error: apiException,
        message: apiException.message,
      ),
    );
  }

  ApiException _mapError(DioException error) {
    final statusCode = error.response?.statusCode;

    final responseData = error.response?.data;

    String message;

    if (responseData is Map<String, dynamic>) {
      message =
          responseData['message']?.toString() ??
          responseData['error']?.toString() ??
          'Something went wrong';
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          message = 'Connection timeout. Please try again.';

        case DioExceptionType.sendTimeout:
          message = 'Request timeout. Please try again.';

        case DioExceptionType.receiveTimeout:
          message = 'Server response timeout.';

        case DioExceptionType.connectionError:
          message = 'Please check your internet connection.';

        case DioExceptionType.cancel:
          message = 'Request was cancelled.';

        default:
          message = 'Something went wrong. Please try again.';
      }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      data: responseData,
    );
  }
}
