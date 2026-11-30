// Auth API: register, login and email verification with error mapping.
import 'package:dio/dio.dart';

import 'api_config.dart';
import 'api_models.dart';

/// Why auth failed — mapped to localized text in the UI.
enum AuthError { invalidCredentials, emailTaken, network, notVerified, other }

class AuthException implements Exception {
  final AuthError kind;
  final String message;

  const AuthException(this.kind, this.message);

  @override
  String toString() => 'AuthException($kind, $message)';
}

/// Registration and login. Deliberately independent of dioProvider:
/// that one injects the Bearer token from authProvider, which in turn
/// uses this repository — its own Dio breaks the cycle.
class AuthRepository {
  AuthRepository({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  static Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
        // Parse 401/409 ourselves — we need DioException with a response.
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    return dio;
  }

  /// Register: no token is issued yet — first confirm via /auth/verify.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post<dynamic>(
        '/auth/register',
        data: {'email': email, 'password': password},
      );
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<ApiAuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return ApiAuthSession.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Verify the email with the code from the letter. Success → session.
  Future<ApiAuthSession> verify({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/verify',
        data: {'email': email, 'code': code},
      );
      return ApiAuthSession.fromJson(response.data ?? const {});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> resendCode({required String email}) async {
    try {
      await _dio.post<dynamic>('/auth/resend', data: {'email': email});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  AuthException _map(DioException e) {
    final status = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return AuthException(
        AuthError.network,
        'Cannot reach the API at ${ApiConfig.baseUrl}',
      );
    }
    if (status == 401) {
      return const AuthException(
        AuthError.invalidCredentials,
        'Invalid email or password',
      );
    }
    if (status == 403) {
      return const AuthException(
        AuthError.notVerified,
        'Email not verified',
      );
    }
    if (status == 409) {
      return const AuthException(
        AuthError.emailTaken,
        'Email already registered',
      );
    }
    return AuthException(
      AuthError.other,
      'Auth failed (HTTP ${status ?? '??'})',
    );
  }
}
