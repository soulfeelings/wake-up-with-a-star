import 'dart:io';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/alarm.dart' as app_models;
import '../models/celebrity_voice.dart';
import 'native_alarm_service.dart';
import 'logger_service.dart';

/// Сервис для планирования и управления будильниками
///
/// Обеспечивает:
/// - Запрос разрешений для работы будильников
/// - Планирование одноразовых и повторяющихся будильников
/// - Отмену будильников
/// - Получение правильных аудиофайлов для будильников
class AlarmSchedulerService {
  static final _logger = Logger('AlarmSchedulerService');

  static final AlarmSchedulerService _instance = AlarmSchedulerService._internal();
  factory AlarmSchedulerService() => _instance;
  AlarmSchedulerService._internal();

  bool _initialized = false;

  /// Инициализация сервиса уведомлений
  Future<void> initialize() async {
    if (_initialized) {
      _logger.warning('Service already initialized');
      return;
    }

    _logger.info('Initializing AlarmSchedulerService');

    // Alarm package only works on Android/iOS
    if (Platform.isAndroid || Platform.isIOS) {
      await Alarm.init();
      _logger.success('Alarm package initialized');
    } else {
      _logger.warning('Platform ${Platform.operatingSystem} not supported for alarms');
    }

    _initialized = true;
  }

  /// Запросить все необходимые разрешения
  ///
  /// Returns true если все критичные разрешения получены
  Future<bool> requestPermissions() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      _logger.info('Permissions not needed on ${Platform.operatingSystem}');
      return true;
    }

    _logger.info('Requesting permissions');

    // 1. Разрешение на уведомления (Android 13+)
    if (!await _requestNotificationPermission()) {
      return false;
    }

    // 2. Разрешение на точные будильники (Android 12+)
    if (!await _requestExactAlarmPermission()) {
      return false;
    }

    // 3. Разрешение на отображение поверх других приложений
    await _requestSystemAlertPermission();

    _logger.success('All permissions granted');
    return true;
  }

  /// Запросить разрешение на уведомления
  Future<bool> _requestNotificationPermission() async {
    _logger.debug('Checking notification permission');

    final status = await Permission.notification.status;
    _logger.debug('Notification permission status: $status');

    if (status.isDenied) {
      _logger.info('Requesting notification permission');
      final result = await Permission.notification.request();

      if (!result.isGranted) {
        _logger.error('Notification permission denied');
        return false;
      }
    }

    _logger.success('Notification permission granted');
    return true;
  }

  /// Запросить разрешение на точные будильники
  Future<bool> _requestExactAlarmPermission() async {
    _logger.debug('Checking exact alarm permission');

    if (await Permission.scheduleExactAlarm.isDenied) {
      _logger.info('Requesting exact alarm permission');
      final status = await Permission.scheduleExactAlarm.request();

      if (!status.isGranted) {
        _logger.error('Exact alarm permission denied');
        return false;
      }
    }

    _logger.success('Exact alarm permission granted');
    return true;
  }

  /// Запросить разрешение на отображение поверх других приложений
  /// Это не критично, но очень желательно для полноэкранного показа
  Future<void> _requestSystemAlertPermission() async {
    _logger.debug('Checking system alert window permission');

    if (await Permission.systemAlertWindow.isDenied) {
      _logger.info('Requesting system alert window permission');
      final status = await Permission.systemAlertWindow.request();

      if (!status.isGranted) {
        _logger.warning('System alert window permission denied - alarm screen may not show automatically');
      } else {
        _logger.success('System alert window permission granted');
      }
    }
  }

  /// Запланировать будильник
  ///
  /// Поддерживает как одноразовые, так и повторяющиеся будильники
  Future<void> scheduleAlarm(app_models.Alarm alarm) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      _logger.warning('Alarm scheduling not supported on ${Platform.operatingSystem}');
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    _logger.info('Scheduling alarm: ${alarm.label} at ${alarm.formattedTime}');

    final now = DateTime.now();
    DateTime scheduledTime = _calculateScheduledTime(now, alarm.time);

    // Получаем путь к аудиофайлу
    final audioPath = _getAudioPath(alarm);
    _logger.debug('Using audio: $audioPath');

    // Планируем основной будильник
    await NativeAlarmService.scheduleAlarm(
      alarmId: alarm.id.hashCode,
      dateTime: scheduledTime,
      audioPath: audioPath,
      volume: alarm.volume / 100.0,
      vibrate: true,
    );

    // Если есть повторяющиеся дни - планируем на каждый день
    if (alarm.repeatDays.isNotEmpty) {
      _logger.debug('Scheduling ${alarm.repeatDays.length} repeat days');
      await _scheduleRepeatDays(alarm, audioPath);
    }

    _logger.success('Alarm scheduled successfully: ${alarm.label}');
  }

  /// Вычислить время следующего срабатывания будильника
  DateTime _calculateScheduledTime(DateTime now, DateTime alarmTime) {
    DateTime scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      alarmTime.hour,
      alarmTime.minute,
    );

    // Если время уже прошло сегодня, планируем на завтра
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    return scheduledTime;
  }

  /// Запланировать будильник на повторяющиеся дни недели
  Future<void> _scheduleRepeatDays(app_models.Alarm alarm, String audioPath) async {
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

  /// Получить следующую дату для указанного дня недели
  ///
  /// [targetDayOfWeek] - день недели (0 = Monday, 6 = Sunday)
  /// [time] - время будильника
  DateTime _getNextDayOfWeek(int targetDayOfWeek, DateTime time) {
    final now = DateTime.now();
    final currentDayOfWeek = now.weekday - 1; // 0 = Monday, 6 = Sunday

    int daysToAdd = (targetDayOfWeek - currentDayOfWeek) % 7;
    if (daysToAdd == 0) {
      daysToAdd = 7; // Если сегодня - то на следующую неделю
    }

    final scheduledDate = now.add(Duration(days: daysToAdd));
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

  /// Отменить будильник по ID
  Future<void> cancelAlarm(String alarmId) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return;
    }

    _logger.info('Canceling alarm: $alarmId');

    final id = alarmId.hashCode;
    await NativeAlarmService.cancelAllAlarms(id);

    _logger.success('Alarm cancelled: $alarmId');
  }

  /// Показать тестовое уведомление (для отладки)
  ///
  /// Устанавливает будильник на 5 секунд в будущем
  Future<void> showTestNotification(app_models.Alarm alarm) async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      _logger.warning('Test notifications not supported on ${Platform.operatingSystem}');
      return;
    }

    if (!_initialized) {
      await initialize();
    }

    _logger.info('Setting test alarm for 5 seconds from now');

    final testTime = DateTime.now().add(const Duration(seconds: 5));
    final audioPath = _getAudioPath(alarm);

    await NativeAlarmService.scheduleAlarm(
      alarmId: 999999, // Специальный ID для тестового будильника
      dateTime: testTime,
      audioPath: audioPath,
      volume: alarm.volume / 100.0,
      vibrate: true,
    );

    _logger.success('Test alarm set');
  }

  /// Проверить, звонит ли сейчас будильник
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

  /// Получить путь к аудиофайлу для будильника
  ///
  /// Приоритет выбора:
  /// 1. Указанный audioVariantId
  /// 2. Первая бесплатная аудиодорожка знаменитости
  /// 3. Любая аудиодорожка знаменитости
  /// 4. Дефолтный звук
  String _getAudioPath(app_models.Alarm alarm) {
    // Получаем знаменитость по voiceId
    final celebrity = getCelebrityById(alarm.voiceId);
    if (celebrity == null) {
      _logger.warning('Celebrity not found for voiceId: ${alarm.voiceId}, using default sound');
      return 'assets/alarm.mp3';
    }

    // Если указан конкретный audioVariantId, используем его
    if (alarm.audioVariantId != null) {
      try {
        final audioVariant = celebrity.audioVariants.firstWhere(
          (v) => v.id == alarm.audioVariantId,
        );
        _logger.debug('Using specific audio variant: ${audioVariant.id}');
        return audioVariant.audioPath;
      } catch (_) {
        _logger.warning('Audio variant ${alarm.audioVariantId} not found');
      }
    }

    // Используем первую бесплатную аудиодорожку по умолчанию
    final freeVariants = celebrity.audioVariants.where((v) => !v.isPremium).toList();
    if (freeVariants.isNotEmpty) {
      _logger.debug('Using free audio variant');
      return freeVariants.first.audioPath;
    }

    // Если нет бесплатных, используем любую первую
    if (celebrity.audioVariants.isNotEmpty) {
      _logger.debug('Using first available audio variant');
      return celebrity.audioVariants.first.audioPath;
    }

    // Fallback на дефолтный звук
    _logger.warning('No audio variants found, using default sound');
    return 'assets/alarm.mp3';
  }
}
