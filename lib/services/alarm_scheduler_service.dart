import 'dart:io';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/alarm.dart' as app_models;

class AlarmSchedulerService {
  static final AlarmSchedulerService _instance = AlarmSchedulerService._internal();
  factory AlarmSchedulerService() => _instance;
  AlarmSchedulerService._internal();

  bool _initialized = false;

  /// Инициализация сервиса уведомлений
  Future<void> initialize() async {
    if (_initialized) return;

    // Alarm package only works on Android/iOS
    if (Platform.isAndroid || Platform.isIOS) {
      await Alarm.init();
    }
    _initialized = true;
  }

  /// Запросить разрешения
  Future<bool> requestPermissions() async {
    // Permission handler only works on Android/iOS
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }

    // Для Android 13+ требуется разрешение на уведомления
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      if (!status.isGranted) {
        return false;
      }
    }

    // Для Android 12+ требуется разрешение на точные будильники
    if (await Permission.scheduleExactAlarm.isDenied) {
      final status = await Permission.scheduleExactAlarm.request();
      if (!status.isGranted) {
        return false;
      }
    }

    return true;
  }

  /// Запланировать будильник
  Future<void> scheduleAlarm(app_models.Alarm alarm) async {
    // Alarm package only works on Android/iOS
    if (!Platform.isAndroid && !Platform.isIOS) {
      print('Alarm scheduling not supported on this platform');
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    final now = DateTime.now();
    DateTime scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      alarm.time.hour,
      alarm.time.minute,
    );

    // Если время уже прошло сегодня, планируем на завтра
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    final alarmSettings = AlarmSettings(
      id: alarm.id.hashCode,
      dateTime: scheduledTime,
      assetAudioPath: 'assets/alarm.mp3', // Нужно добавить звуковой файл
      loopAudio: true,
      vibrate: true,
      volume: alarm.volume / 100.0,
      fadeDuration: 3.0,
      notificationTitle: 'Будильник',
      notificationBody: alarm.label.isNotEmpty ? alarm.label : 'Время просыпаться!',
      enableNotificationOnKill: true,
    );

    await Alarm.set(alarmSettings: alarmSettings);

    // Если есть повторяющиеся дни - планируем на каждый день
    if (alarm.repeatDays.isNotEmpty) {
      for (int dayOfWeek in alarm.repeatDays) {
        final nextDayTime = _getNextDayOfWeek(dayOfWeek, alarm.time);
        final repeatAlarmSettings = AlarmSettings(
          id: alarm.id.hashCode + dayOfWeek + 1000,
          dateTime: nextDayTime,
          assetAudioPath: 'assets/alarm.mp3',
          loopAudio: true,
          vibrate: true,
          volume: alarm.volume / 100.0,
          fadeDuration: 3.0,
          notificationTitle: 'Будильник',
          notificationBody: alarm.label.isNotEmpty ? alarm.label : 'Время просыпаться!',
          enableNotificationOnKill: true,
        );
        await Alarm.set(alarmSettings: repeatAlarmSettings);
      }
    }

    print('Alarm scheduled: ${alarm.label} at ${alarm.formattedTime}');
  }

  /// Получить следующий день недели
  DateTime _getNextDayOfWeek(int targetDayOfWeek, DateTime time) {
    final now = DateTime.now();
    int currentDayOfWeek = now.weekday - 1; // 0 = Monday, 6 = Sunday

    int daysToAdd = (targetDayOfWeek - currentDayOfWeek) % 7;
    if (daysToAdd == 0) daysToAdd = 7; // Если сегодня - то на следующую неделю

    DateTime scheduledDate = now.add(Duration(days: daysToAdd));
    DateTime scheduledTime = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      time.hour,
      time.minute,
    );

    // Если время уже прошло сегодня, планируем на следующую неделю
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 7));
    }

    return scheduledTime;
  }

  /// Отменить будильник
  Future<void> cancelAlarm(String alarmId) async {
    // Alarm package only works on Android/iOS
    if (!Platform.isAndroid && !Platform.isIOS) {
      return;
    }

    final id = alarmId.hashCode;

    // Отменить основной будильник
    await Alarm.stop(id);

    // Отменить все варианты для повторяющихся будильников
    for (int i = 0; i < 7; i++) {
      await Alarm.stop(id + i + 1000);
    }

    print('Alarm cancelled: $alarmId');
  }

  /// Показать немедленное уведомление (для тестирования)
  Future<void> showTestNotification(app_models.Alarm alarm) async {
    // Alarm package only works on Android/iOS
    if (!Platform.isAndroid && !Platform.isIOS) {
      print('Test notifications not supported on this platform');
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    // Устанавливаем будильник на 5 секунд в будущем для теста
    final testTime = DateTime.now().add(const Duration(seconds: 5));

    final alarmSettings = AlarmSettings(
      id: 999999, // Специальный ID для тестового будильника
      dateTime: testTime,
      assetAudioPath: 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      volume: alarm.volume / 100.0,
      fadeDuration: 3.0,
      notificationTitle: 'Тестовый будильник',
      notificationBody: alarm.label.isNotEmpty ? alarm.label : 'Тест!',
      enableNotificationOnKill: false,
    );

    await Alarm.set(alarmSettings: alarmSettings);
    print('Test alarm set for 5 seconds from now');
  }

  /// Проверить, звонит ли сейчас какой-либо будильник
  static bool isRinging(int alarmId) {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return false;
    }
    return Alarm.getAlarm(alarmId) != null;
  }

  /// Остановить звонящий будильник
  static Future<void> stopRinging(int alarmId) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return;
    }
    await Alarm.stop(alarmId);
  }
}
