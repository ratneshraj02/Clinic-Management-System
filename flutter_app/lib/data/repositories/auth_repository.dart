// Auth repository: login + logout.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dio/dio.dart';

import '../../core/utils/storage_service.dart';
import '../models/user_model.dart';
import 'base_repository.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());

class AuthRepository extends BaseRepository {
  AuthRepository();

  /// POST /api/auth/login
  Future<LoginResponse> login(LoginRequest request) async {
    return guard(() async {
      final response = await dio.post(
        '/auth/login',
        data: request.toJson(),
        // A failed login must not clear an existing session.
        options: Options(extra: {'skipAuth': true}),
      );
      return LoginResponse.fromJson(response.data as Map<String, dynamic>);
    });
  }

  /// Persist token + user after a successful login.
  Future<void> saveSession(LoginResponse response) async {
    await StorageService.instance.saveToken(response.token);
    await StorageService.instance.saveUser(response.user.toJson());
  }

  /// Clear persisted session.
  Future<void> logout() async {
    await StorageService.instance.clear();
  }

  /// Load persisted session (token + user) on app start.
  Future<bool> hasSession() async {
    final token = StorageService.instance.getToken();
    if (token == null || token.isEmpty) return false;
    return true;
  }

  UserModel? currentUser() {
    final raw = StorageService.instance.getUser();
    if (raw == null) return null;
    return UserModel.fromJson(raw);
  }
}
