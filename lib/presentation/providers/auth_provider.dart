import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/result.dart';
import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/storage_service.dart';
import 'core_providers.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatus status;
  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    required this.status,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, isLoading, errorMessage];
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final StorageService _storageService;

  AuthNotifier({
    required AuthService authService,
    required StorageService storageService,
  })  : _authService = authService,
        _storageService = storageService,
        super(const AuthState(status: AuthStatus.unknown)) {
    _restoreSession();
  }

  void _restoreSession() {
    final isLoggedIn = _storageService.isLoggedIn();
    final user = _storageService.getUser();

    if (isLoggedIn && user != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _authService.login(
      username: username,
      password: password,
    );

    if (result is Success<AuthSession>) {
      final session = result.data;
      await _storageService.saveSession(
        token: session.token,
        user: session.user,
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        user: session.user,
        isLoading: false,
      );
      return true;
    } else if (result is Failure<AuthSession>) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: result.exception.message,
      );
      return false;
    }

    state = state.copyWith(isLoading: false);
    return false;
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return AuthNotifier(
    authService: authService,
    storageService: storageService,
  );
});
