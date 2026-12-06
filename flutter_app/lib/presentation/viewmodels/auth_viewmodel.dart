// Auth ViewModel (MVVM): exposes auth state to the UI.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/storage_service.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

/// Immutable auth state.
@immutable
class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// The currently logged-in user (null when not authenticated).
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authViewModelProvider).user;
});

/// Whether a user is currently logged in.
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authViewModelProvider).user != null;
});

/// Auth ViewModel.
class AuthViewModel extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    // StorageService is initialized in main() before the app is created, so the
    // persisted session can be restored synchronously.
    final user = StorageService.instance.isLoggedIn ? _repo.currentUser() : null;
    return AuthState(user: user);
  }

  /// POST /api/auth/login then persist the session.
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final response = await _repo.login(
        LoginRequest(email: email.trim(), password: password),
      );
      await _repo.saveSession(response);
      state = AuthState(user: response.user);
      return true;
    } catch (e) {
      state = AuthState(error: e.toString());
      return false;
    }
  }

  /// Clear the session.
  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState();
  }
}

final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);
