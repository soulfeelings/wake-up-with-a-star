import 'package:flutter/foundation.dart';

/// Сервис для логирования с уровнями важности
class Logger {
  final String _tag;

  Logger(this._tag);

  /// Информационное сообщение
  void info(String message) {
    if (kDebugMode) {
      debugPrint('ℹ️ [$_tag] $message');
    }
  }

  /// Сообщение об успехе
  void success(String message) {
    if (kDebugMode) {
      debugPrint('✅ [$_tag] $message');
    }
  }

  /// Предупреждение
  void warning(String message) {
    if (kDebugMode) {
      debugPrint('⚠️ [$_tag] $message');
    }
  }

  /// Ошибка
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('❌ [$_tag] $message');
      if (error != null) {
        debugPrint('Error: $error');
      }
      if (stackTrace != null) {
        debugPrint('StackTrace: $stackTrace');
      }
    }
  }

  /// Отладочное сообщение
  void debug(String message) {
    if (kDebugMode) {
      debugPrint('🔍 [$_tag] $message');
    }
  }
}
