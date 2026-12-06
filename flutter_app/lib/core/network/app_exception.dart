import 'package:dio/dio.dart';

class AppException implements Exception {
  final AppExceptionType type;
  final String message;
  final int? statusCode;

  AppException({required this.type, required this.message, this.statusCode});

  @override
  String toString() =>
      'AppException($type, $message${statusCode != null ? ' (status: $statusCode)' : ''})';

  factory AppException.fromDio(DioException e) {
    final statusCode = e.response?.statusCode;
    final type = switch (statusCode) {
      401 => AppExceptionType.unauthorized,
      403 => AppExceptionType.forbidden,
      404 => AppExceptionType.notFound,
      409 => AppExceptionType.conflict,
      500 || 502 || 503 || 504 => AppExceptionType.server,
      null => AppExceptionType.network,
      _ => AppExceptionType.unknown,
    };
    return AppException(
      type: type,
      message: e.message ?? 'An unexpected error occurred.',
      statusCode: statusCode,
    );
  }
}

enum AppExceptionType {
  network,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  server,
  unknown,
}
