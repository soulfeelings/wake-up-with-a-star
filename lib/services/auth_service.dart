import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_profile.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseClient _client = SupabaseConfig.client;
  final SupabaseService _supabaseService = SupabaseService();

  /// Получить текущего пользователя
  User? get currentUser => _client.auth.currentUser;

  /// Проверить, авторизован ли пользователь
  bool get isAuthenticated => currentUser != null;

  /// Получить ID текущего пользователя
  String? get currentUserId => currentUser?.id;

  /// Регистрация с email и паролем
  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Создать профиль пользователя в базе данных
        await _supabaseService.createUserProfile(
          userId: response.user!.id,
          name: name,
        );

        // Разблокировать первую знаменитость
        await _supabaseService.unlockCelebrity(response.user!.id, 'arnold');

        return AuthResult.success(response.user!);
      } else {
        return AuthResult.error('Ошибка регистрации');
      }
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Вход с email и паролем
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return AuthResult.success(response.user!);
      } else {
        return AuthResult.error('Ошибка входа');
      }
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Выход из аккаунта
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Сброс пароля
  Future<AuthResult> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return AuthResult.success(null);
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Обновить профиль пользователя
  Future<AuthResult> updateProfile({
    String? displayName,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['display_name'] = displayName;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      await _client.auth.updateUser(
        UserAttributes(
          data: updates,
        ),
      );

      return AuthResult.success(currentUser);
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Изменить email
  Future<AuthResult> updateEmail(String newEmail) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(email: newEmail),
      );
      return AuthResult.success(currentUser);
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Изменить пароль
  Future<AuthResult> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return AuthResult.success(currentUser);
    } on AuthException catch (e) {
      return AuthResult.error(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.error('Неизвестная ошибка: $e');
    }
  }

  /// Получить профиль текущего пользователя
  Future<UserProfile?> getCurrentUserProfile() async {
    if (currentUserId == null) return null;
    return await _supabaseService.getUserProfile(currentUserId!);
  }

  /// Подписаться на изменения состояния авторизации
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Получить читаемое сообщение об ошибке
  String _getAuthErrorMessage(AuthException e) {
    switch (e.message) {
      case 'Invalid login credentials':
        return 'Неверный email или пароль';
      case 'User already registered':
        return 'Пользователь с таким email уже существует';
      case 'Email not confirmed':
        return 'Email не подтвержден. Проверьте почту';
      case 'Password should be at least 6 characters':
        return 'Пароль должен содержать минимум 6 символов';
      case 'Unable to validate email address: invalid format':
        return 'Неверный формат email';
      default:
        return e.message;
    }
  }
}

/// Результат операции аутентификации
class AuthResult {
  final User? user;
  final String? error;
  final bool isSuccess;

  AuthResult.success(this.user)
      : error = null,
        isSuccess = true;

  AuthResult.error(this.error)
      : user = null,
        isSuccess = false;
}
