import 'package:flutter/services.dart';

class NativeAlarmService {
  static const platform = MethodChannel('com.alarm.alarm_app/native_alarm');
  static const alarmChannel = MethodChannel('com.alarm.alarm_app/alarm');

  /// Запланировать будильник через нативный AlarmManager
  static Future<void> scheduleAlarm({
    required int alarmId,
    required DateTime dateTime,
    required String audioPath,
    required double volume,
    required bool vibrate,
  }) async {
    try {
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
