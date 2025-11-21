import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';
import '../services/supabase_service.dart';

/// Простой сервис авторизации по name/password без email
class SimpleAuthService {
  static const String _currentUserIdKey = 'current_user_id';
  static const String _currentNameKey = 'current_name';

  final _client = SupabaseConfig.client;
  final _supabaseService = SupabaseService();

  /// Хеширование пароля
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  /// Регистрация нового пользователя
  Future<AuthResult> signUp({
    required String name,
    required String password,
  }) async {
    try {
      // Проверить, существует ли пользователь с таким именем
      final existingUser = await _client
          .from('user_profiles')
          .select('id')
          .eq('name', name)
          .maybeSingle();

      if (existingUser != null) {
        return AuthResult.error('Пользователь с таким логином уже существует');
      }

      // Создать профиль с паролем
      final passwordHash = _hashPassword(password);

      final response = await _client
          .from('user_profiles')
          .insert({
            'name': name,
            'password_hash': passwordHash,
            'avatar_url': '',
          })
          .select()
          .single();

      final userId = response['id'] as String;

      // Разблокировать Arnold
      await _supabaseService.unlockCelebrity(userId, 'arnold');

      // Сохранить сессию
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserIdKey, userId);
      await prefs.setString(_currentNameKey, name);

      return AuthResult.success(userId, name);
    } catch (e) {
      return AuthResult.error('Ошибка регистрации: $e');
    }
  }

  /// Вход
  Future<AuthResult> signIn({
    required String name,
    required String password,
  }) async {
    try {
      final passwordHash = _hashPassword(password);

      final response = await _client
          .from('user_profiles')
          .select('id, name')
          .eq('name', name)
          .eq('password_hash', passwordHash)
          .maybeSingle();

      if (response == null) {
        return AuthResult.error('Неверный логин или пароль');
      }

      final userId = response['id'] as String;
      final userName = response['name'] as String;

      // Сохранить сессию
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserIdKey, userId);
      await prefs.setString(_currentNameKey, userName);

      return AuthResult.success(userId, userName);
    } catch (e) {
      return AuthResult.error('Ошибка входа: $e');
    }
  }

  /// Выход
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    await prefs.remove(_currentNameKey);
  }

  /// Проверить авторизацию
  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_currentUserIdKey);
  }

  /// Получить ID текущего пользователя
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  /// Получить имя (логин) текущего пользователя
  Future<String?> getCurrentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentNameKey);
  }

  /// Изменить пароль
  Future<AuthResult> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final userId = await getCurrentUserId();
      if (userId == null) {
        return AuthResult.error('Не авторизован');
      }

      // Проверить старый пароль
      final oldHash = _hashPassword(oldPassword);
      final check = await _client
          .from('user_profiles')
          .select('id')
          .eq('id', userId)
          .eq('password_hash', oldHash)
          .maybeSingle();

      if (check == null) {
        return AuthResult.error('Неверный текущий пароль');
      }

      // Обновить пароль
      final newHash = _hashPassword(newPassword);
      await _client
          .from('user_profiles')
          .update({'password_hash': newHash})
          .eq('id', userId);

      return AuthResult.success(userId, null);
    } catch (e) {
      return AuthResult.error('Ошибка изменения пароля: $e');
    }
  }
}

/// Результат операции аутентификации
class AuthResult {
  final String? userId;
  final String? name;
  final String? error;
  final bool isSuccess;

  AuthResult.success(this.userId, this.name)
      : error = null,
        isSuccess = true;

  AuthResult.error(this.error)
      : userId = null,
        name = null,
        isSuccess = false;
}
