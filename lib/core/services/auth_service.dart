import 'package:get/get.dart';
import '../../data/models/auth_model.dart';
import '../../data/repositories/auth_repository.dart';
import 'session_service.dart';

class AuthService extends GetxService {
  final IAuthRepository repository;
  final SessionService sessionService;

  AuthService({
    required this.repository,
    required this.sessionService,
  });

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await repository.login(
      email: email,
      password: password,
    );

    if (response.success && response.user != null) {
      await sessionService.saveSession(
        user: response.user!,
        token: response.token ?? response.accessToken,
        refreshToken: response.refreshToken,
      );
    }

    return response;
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    String? countryCode,
    required String password,
  }) async {
    return await repository.register(
      fullName: fullName,
      email: email,
      phone: phone,
      countryCode: countryCode,
      password: password,
    );
  }

  Future<AuthResponse> refreshToken() async {
    final currentRefreshToken = sessionService.refreshToken.value ?? sessionService.currentUser.value?.refreshToken;
    if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
      return AuthResponse.failure(message: 'No active session or refresh token');
    }

    final response = await repository.refreshToken(currentRefreshToken);
    if (response.success && response.user != null) {
      await sessionService.saveSession(
        user: response.user!,
        token: response.token ?? response.accessToken,
        refreshToken: response.refreshToken ?? currentRefreshToken,
      );
    } else if (response.isUnauthorized) {
      // Only clear session when the backend explicitly rejects/revokes the token.
      // Preserve saved login across offline launches, timeouts, or server cold starts.
      await sessionService.clearSession();
    }
    return response;
  }

  Future<AuthResponse> verifyEmail({required String email, String? code}) async {
    final response = await repository.verifyEmail(email: email, code: code);
    if (response.success && response.user != null && sessionService.currentUser.value != null) {
      sessionService.currentUser.value = sessionService.currentUser.value!.copyWith(
        isEmailVerified: response.user!.isEmailVerified,
      );
      await sessionService.saveSession(
        user: sessionService.currentUser.value!,
        token: sessionService.accessToken.value,
        refreshToken: sessionService.refreshToken.value,
      );
    }
    return response;
  }

  Future<AuthResponse> forgotPassword({
    required String identifier,
  }) async {
    return await repository.forgotPassword(
      identifier: identifier,
    );
  }

  Future<void> logout() async {
    try {
      await repository.logout(refreshToken: sessionService.refreshToken.value);
    } catch (_) {}
    await sessionService.clearSession();
  }
}
