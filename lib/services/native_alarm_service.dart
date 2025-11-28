import 'package:flutter/services.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'logger_service.dart';

/// Глобальная callback-функция для android_alarm_manager_plus
/// ВАЖНО: Должна быть top-level функцией (не методом класса)
@pragma('vm:entry-point')
void alarmCallback(int alarmId) {
  final logger = Logger('AlarmCallback');
  logger.info('ALARM CALLBACK TRIGGERED! alarmId=$alarmId');

  // Отправляем событие через MethodChannel
  const alarmChannel = MethodChannel('com.alarm.alarm_app/alarm');
  alarmChannel.invokeMethod('showAlarmScreen', alarmId);

  // Вызываем callback если установлен
  NativeAlarmService.onShowAlarmScreen?.call(alarmId);
}

/// Сервис для работы с нативными будильниками Android
///
/// Обеспечивает:
/// - Планирование будильников через AlarmManager
/// - Обработку событий будильников
/// - Управление звуком и вибрацией
class NativeAlarmService {
  static final _logger = Logger('NativeAlarmService');

  // Method channels
  static const platform = MethodChannel('com.alarm.alarm_app/native_alarm');
  static const alarmChannel = MethodChannel('com.alarm.alarm_app/alarm');

  // Callbacks для событий будильника
  static Function(int)? onShowAlarmScreen;
  static Function(int)? onAlarmDismissed;
  static Function(int)? onAlarmSnoozed;

  static bool _initialized = false;

  /// Инициализировать сервис и прослушивание событий от нативного кода
  static Future<void> initialize() async {
    if (_initialized) {
      _logger.warning('Service already initialized');
      return;
    }

    _logger.info('Initializing NativeAlarmService');

    try {
      // Инициализируем android_alarm_manager_plus
      await AndroidAlarmManager.initialize();
      _logger.success('AndroidAlarmManager initialized');

      // Настраиваем обработчик событий
      alarmChannel.setMethodCallHandler(_handleMethodCall);

      _initialized = true;
      _logger.success('NativeAlarmService initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('Failed to initialize', e, stackTrace);
      rethrow;
    }
  }

  /// Обработчик вызовов методов от нативного кода
  static Future<void> _handleMethodCall(MethodCall call) async {
    _logger.debug('Received method call: ${call.method}, args: ${call.arguments}');

    try {
      final alarmId = call.arguments as int;

      switch (call.method) {
        case 'showAlarmScreen':
          _logger.info('Alarm event received for ID: $alarmId');
          onShowAlarmScreen?.call(alarmId);
          break;

        case 'alarmDismissed':
          _logger.info('Alarm dismissed for ID: $alarmId');
          onAlarmDismissed?.call(alarmId);
          break;

        case 'alarmSnoozed':
          _logger.info('Alarm snoozed for ID: $alarmId');
          onAlarmSnoozed?.call(alarmId);
          break;

        default:
          _logger.warning('Unknown method: ${call.method}');
      }
    } catch (e, stackTrace) {
      _logger.error('Error handling method call', e, stackTrace);
    }
  }

  /// Запланировать будильник через нативный AlarmManager
  ///
  /// [alarmId] - уникальный идентификатор будильника
  /// [dateTime] - время срабатывания
  /// [audioPath] - путь к аудиофайлу (относительно assets/)
  /// [volume] - громкость от 0.0 до 100.0
  /// [vibrate] - включить вибрацию
  static Future<void> scheduleAlarm({
    required int alarmId,
    required DateTime dateTime,
    required String audioPath,
    required double volume,
    required bool vibrate,
  }) async {
    _logger.info('Scheduling alarm ID=$alarmId at $dateTime');

    try {
      // Используем android_alarm_manager_plus для надежного срабатывания
      // exact - точное время (важно для будильника!)
      // wakeup - будит устройство из сна
      // alarmClock - максимальный приоритет, показывает иконку будильника
      await AndroidAlarmManager.oneShotAt(
        dateTime,
        alarmId,
        alarmCallback,
        exact: true,
        wakeup: true,
        alarmClock: true,
      );

      // Сохраняем параметры звука через нативный метод
      final normalizedAudioPath = audioPath.replaceFirst('assets/', 'flutter_assets/');
      await platform.invokeMethod('scheduleAlarm', {
        'alarmId': alarmId,
        'timestamp': dateTime.millisecondsSinceEpoch,
        'audioPath': normalizedAudioPath,
        'volume': volume,
        'vibrate': vibrate,
      });

      _logger.success('Alarm scheduled successfully: ID=$alarmId');
    } on PlatformException catch (e, stackTrace) {
      _logger.error('Failed to schedule alarm', e, stackTrace);
      rethrow;
    }
  }

  /// Отменить будильник по ID
  static Future<void> cancelAlarm(int alarmId) async {
    _logger.info('Canceling alarm ID=$alarmId');

    try {
      // Отменяем через android_alarm_manager_plus
      await AndroidAlarmManager.cancel(alarmId);

      // Также отменяем через нативный метод
      await platform.invokeMethod('cancelAlarm', {'alarmId': alarmId});

      _logger.success('Alarm canceled: ID=$alarmId');
    } on PlatformException catch (e, stackTrace) {
      _logger.error('Failed to cancel alarm', e, stackTrace);
      rethrow;
    }
  }

  /// Отменить все будильники для базового ID (включая повторяющиеся)
  ///
  /// Отменяет базовый ID и 7 дополнительных ID для повторяющихся будильников
  static Future<void> cancelAllAlarms(int baseId) async {
    _logger.info('Canceling all alarms for base ID=$baseId');

    try {
      // Отменяем базовый ID
      await AndroidAlarmManager.cancel(baseId);

      // Отменяем все повторяющиеся ID (для каждого дня недели)
      for (int i = 0; i < 7; i++) {
        await AndroidAlarmManager.cancel(baseId + i + 1000);
      }

      // Также отменяем через нативный метод
      await platform.invokeMethod('cancelAllAlarms', {'baseId': baseId});

      _logger.success('All alarms canceled for base ID: $baseId');
    } on PlatformException catch (e, stackTrace) {
      _logger.error('Failed to cancel all alarms', e, stackTrace);
      rethrow;
    }
  }

  /// Остановить звук будильника
  static Future<void> stopAlarmSound() async {
    _logger.info('Stopping alarm sound');

    try {
      // Останавливаем через новый метод, который останавливает AlarmSoundService
      await platform.invokeMethod('stopAlarmSound');
      _logger.success('Alarm sound stopped successfully');
    } on PlatformException catch (e, stackTrace) {
      _logger.error('Failed to stop alarm sound', e, stackTrace);
      rethrow;
    }
  }
}
