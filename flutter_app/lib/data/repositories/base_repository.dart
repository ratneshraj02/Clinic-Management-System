// Base repository with the shared Dio client and centralized error conversion.
import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/app_exception.dart';

abstract class BaseRepository {
  BaseRepository() : _dio = ApiClient.instance.dio;

  final Dio _dio;

  Dio get dio => _dio;

  /// Run a request, converting any [DioException] into an [AppException].
  Future<T> guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }
}
