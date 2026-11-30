// Auth state: session persistence and login/register/verify flows.
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_providers.dart';
import '../../core/preferences.dart';
import '../api/api_config.dart';
import '../api/api_models.dart';
import '../api/auth_repository.dart';

/// Signed-in user. null = guest mode (legacy x-user-id).
class AuthSession {
  final String token;
  final String userId;
  final String email;

  const AuthSession({
    required this.token,
    required this.userId,
    required this.email,
  });

  static AuthSession? fromPrefs(SharedPreferences prefs) {
    final token = readAuthToken(prefs);
    final userId = readAuthUserId(prefs);
    final email = readAuthEmail(prefs);
    if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
      return null;
    }
    return AuthSession(token: token, userId: userId, email: email ?? '');
  }
}

/// Separate Dio for login/register — no Bearer header.
/// Cannot use dioProvider: it watches authProvider, a cycle.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(() => dio.close(force: true));
  return AuthRepository(dio: dio);
});

/// Holds the session: restores from prefs on start, writes/clears them
/// on sign-in/out. dioProvider watches this state and sets the
/// Authorization: Bearer header.
class AuthNotifier extends Notifier<AuthSession?> {
  @override
  AuthSession? build() =>
      AuthSession.fromPrefs(ref.read(sharedPreferencesProvider));

  /// Register without signing in: session arrives after /auth/verify.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await ref
        .read(authRepositoryProvider)
        .register(email: email, password: password);
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final session = await repository.login(email: email, password: password);
    await _persist(session);
  }

  /// Verify the code from the email → active session.
  Future<void> verifyCode({
    required String email,
    required String code,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final session = await repository.verify(email: email, code: code);
    await _persist(session);
  }

  /// "Email not received" — request a new code.
  Future<void> resendCode({required String email}) async {
    await ref.read(authRepositoryProvider).resendCode(email: email);
  }

  Future<void> signOut() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(authTokenKey);
    await prefs.remove(authUserIdKey);
    await prefs.remove(authEmailKey);
    state = null;
  }

  Future<void> _persist(ApiAuthSession apiSession) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(authTokenKey, apiSession.token);
    await prefs.setString(authUserIdKey, apiSession.user.id);
    await prefs.setString(authEmailKey, apiSession.user.email);
    state = AuthSession(
      token: apiSession.token,
      userId: apiSession.user.id,
      email: apiSession.user.email,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthSession?>(
  AuthNotifier.new,
);
