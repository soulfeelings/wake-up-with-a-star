import 'dart:io';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/alarm.dart' as app_models;
import '../models/celebrity_voice.dart';
import 'native_alarm_service.dart';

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
    print('🔔 Checking notification permission...');
    final notificationStatus = await Permission.notification.status;
    print('🔔 Notification permission status: $notificationStatus');

    if (notificationStatus.isDenied) {
      print('🔔 Requesting notification permission...');
      final status = await Permission.notification.request();
      print('🔔 Notification permission result: $status');
      if (!status.isGranted) {
        print('❌ Notification permission denied!');
        return false;
      }
    }
    print('✅ Notification permission granted!');

    // Для Android 12+ требуется разрешение на точные будильники
    if (await Permission.scheduleExactAlarm.isDenied) {
      final status = await Permission.scheduleExactAlarm.request();
      if (!status.isGranted) {
        return false;
      }
    }

    // КРИТИЧЕСКИ ВАЖНО: Разрешение на отображение поверх других приложений
    // Это ОБЯЗАТЕЛЬНО для полноэкранного показа будильника
    if (await Permission.systemAlertWindow.isDenied) {
      print('🔔 Requesting SYSTEM_ALERT_WINDOW permission...');
      final status = await Permission.systemAlertWindow.request();
      if (!status.isGranted) {
        print('❌ SYSTEM_ALERT_WINDOW permission denied! Alarm screen may not show automatically.');
        // Продолжаем даже если отказано - будет работать только с уведомлениями
      } else {
        print('✅ SYSTEM_ALERT_WINDOW permission granted!');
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

    // Получаем путь к аудиофайлу из модели будильника
    String audioPath = _getAudioPath(alarm);

    // Используем НАТИВНЫЙ AlarmManager вместо пакета alarm
    await NativeAlarmService.scheduleAlarm(
      alarmId: alarm.id.hashCode,
      dateTime: scheduledTime,
      audioPath: audioPath,
      volume: alarm.volume / 100.0,
      vibrate: true,
    );

    // Если есть повторяющиеся дни - планируем на каждый день
    if (alarm.repeatDays.isNotEmpty) {
      for (int dayOfWeek in alarm.repeatDays) {
        final nextDayTime = _getNextDayOfWeek(dayOfWeek, alarm.time);
        await NativeAlarmService.scheduleAlarm(
          alarmId: alarm.id.hashCode + dayOfWeek + 1000,
          dateTime: nextDayTime,
          audioPath: audioPath,
          volume: alarm.volume / 100.0,
          vibrate: true,
        );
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

    // Используем НАТИВНЫЙ метод для отмены
    await NativeAlarmService.cancelAllAlarms(id);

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

    // Получаем путь к аудиофайлу из модели будильника
    String audioPath = _getAudioPath(alarm);

    // Используем НАТИВНЫЙ AlarmManager для теста
    await NativeAlarmService.scheduleAlarm(
      alarmId: 999999, // Специальный ID для тестового будильника
      dateTime: testTime,
      audioPath: audioPath,
      volume: alarm.volume / 100.0,
      vibrate: true,
    );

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

  /// Получить путь к аудиофайлу из модели будильника
  String _getAudioPath(app_models.Alarm alarm) {
    // Получаем знаменитость по voiceId
    final celebrity = getCelebrityById(alarm.voiceId);
    if (celebrity == null) {
      // Если знаменитость не найдена, используем дефолтный звук
      return 'assets/alarm.mp3';
    }

    // Если указан конкретный audioVariantId, используем его
    if (alarm.audioVariantId != null) {
      try {
        final audioVariant = celebrity.audioVariants.firstWhere(
          (v) => v.id == alarm.audioVariantId,
        );
        return audioVariant.audioPath;
      } catch (_) {
        // Если вариант не найден, используем первый доступный
      }
    }

    // Используем первую бесплатную аудиодорожку по умолчанию
    final freeVariants = celebrity.audioVariants.where((v) => !v.isPremium).toList();
    if (freeVariants.isNotEmpty) {
      return freeVariants.first.audioPath;
    }

    // Если нет бесплатных, используем любую первую
    if (celebrity.audioVariants.isNotEmpty) {
      return celebrity.audioVariants.first.audioPath;
    }

    // Fallback на дефолтный звук
    return 'assets/alarm.mp3';
  }
}
