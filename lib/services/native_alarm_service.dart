import 'package:flutter/services.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

// Глобальная callback-функция для android_alarm_manager_plus
// ВАЖНО: Должна быть top-level функцией (не методом класса)
@pragma('vm:entry-point')
void alarmCallback(int alarmId) {
  print('🔔🔔🔔 ALARM CALLBACK TRIGGERED! alarmId=$alarmId');

  // Отправляем событие через MethodChannel
  const alarmChannel = MethodChannel('com.alarm.alarm_app/alarm');
  alarmChannel.invokeMethod('showAlarmScreen', alarmId);

  // Вызываем callback если установлен
  NativeAlarmService.onShowAlarmScreen?.call(alarmId);
}

class NativeAlarmService {
  static const platform = MethodChannel('com.alarm.alarm_app/native_alarm');
  static const alarmChannel = MethodChannel('com.alarm.alarm_app/alarm');

  /// Callback для обработки события показа экрана будильника
  static Function(int)? onShowAlarmScreen;

  /// Callback для обработки отключения будильника из уведомления
  static Function(int)? onAlarmDismissed;

  /// Callback для обработки отложения будильника из уведомления
  static Function(int)? onAlarmSnoozed;

  static bool _initialized = false;

  /// Инициализировать прослушивание событий от нативного кода
  static Future<void> initialize() async {
    if (_initialized) {
      print('⚠️ NativeAlarmService already initialized');
      return;
    }

    print('🎯 NativeAlarmService.initialize() called');

    // Инициализируем android_alarm_manager_plus
    await AndroidAlarmManager.initialize();
    print('✅ AndroidAlarmManager initialized');

    alarmChannel.setMethodCallHandler((call) async {
      print('🔔 MethodChannel received call: ${call.method} with args: ${call.arguments}');

      switch (call.method) {
        case 'showAlarmScreen':
          final alarmId = call.arguments as int;
          print('🔔🔔🔔 ALARM EVENT RECEIVED! alarmId=$alarmId');
          onShowAlarmScreen?.call(alarmId);
          break;

        case 'alarmDismissed':
          final alarmId = call.arguments as int;
          print('✖️ ALARM DISMISSED! alarmId=$alarmId');
          onAlarmDismissed?.call(alarmId);
          break;

        case 'alarmSnoozed':
          final alarmId = call.arguments as int;
          print('💤 ALARM SNOOZED! alarmId=$alarmId');
          onAlarmSnoozed?.call(alarmId);
          break;
      }
    });

    _initialized = true;
    print('✅ NativeAlarmService initialized, handler set');
  }

  /// Запланировать будильник через нативный AlarmManager
  static Future<void> scheduleAlarm({
    required int alarmId,
    required DateTime dateTime,
    required String audioPath,
    required double volume,
    required bool vibrate,
  }) async {
    try {
      // Используем android_alarm_manager_plus для надежного срабатывания
      // oneShot - срабатывает один раз в указанное время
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

      // Также сохраняем параметры звука через старый метод для совместимости
      // (звук все равно воспроизводится через AlarmService)
      await platform.invokeMethod('scheduleAlarm', {
        'alarmId': alarmId,
        'timestamp': dateTime.millisecondsSinceEpoch,
        'audioPath': audioPath.replaceFirst('assets/', 'flutter_assets/'),
        'volume': volume,
        'vibrate': vibrate,
      });

      print('✅ Native alarm scheduled: ID=$alarmId, time=${dateTime.toString()}');
    } on PlatformException catch (e) {
      print('❌ Failed to schedule native alarm: ${e.message}');
      rethrow;
    }
  }

  /// Отменить будильник
  static Future<void> cancelAlarm(int alarmId) async {
    try {
      // Отменяем через android_alarm_manager_plus
      await AndroidAlarmManager.cancel(alarmId);

      // Также отменяем через старый метод для совместимости
      await platform.invokeMethod('cancelAlarm', {'alarmId': alarmId});

      print('✅ Native alarm canceled: ID=$alarmId');
    } on PlatformException catch (e) {
      print('❌ Failed to cancel native alarm: ${e.message}');
      rethrow;
    }
  }

  /// Отменить все будильники для базового ID (включая повторяющиеся)
  static Future<void> cancelAllAlarms(int baseId) async {
    try {
      // Отменяем базовый ID
      await AndroidAlarmManager.cancel(baseId);

      // Отменяем все повторяющиеся ID
      for (int i = 0; i < 7; i++) {
        await AndroidAlarmManager.cancel(baseId + i + 1000);
      }

      // Также отменяем через старый метод для совместимости
      await platform.invokeMethod('cancelAllAlarms', {'baseId': baseId});

      print('✅ All native alarms canceled for base ID: $baseId');
    } on PlatformException catch (e) {
      print('❌ Failed to cancel all native alarms: ${e.message}');
      rethrow;
    }
  }

  /// Остановить звук будильника
  static Future<void> stopAlarmSound() async {
    try {
      await alarmChannel.invokeMethod('stopAlarm');
      print('✅ Alarm sound stopped');
    } on PlatformException catch (e) {
      print('❌ Failed to stop alarm sound: ${e.message}');
      rethrow;
    }
  }
}
