import 'package:alarm_app/models/alarm.dart';
import 'package:alarm_app/models/user_profile.dart';
import 'package:alarm_app/services/supabase_service.dart';

/// Примеры использования SupabaseService
class SupabaseUsageExample {
  final SupabaseService _service = SupabaseService();

  /// Пример: Создание нового пользователя
  Future<void> exampleCreateUser(String userId) async {
    final profile = await _service.createUserProfile(
      userId: userId,
      name: 'Александр',
    );

    if (profile != null) {
      print('Профиль создан! ID: ${profile.id}');
    }
  }

  /// Пример: Получение профиля пользователя
  Future<void> exampleGetUserProfile(String userId) async {
    final profile = await _service.getUserProfile(userId);

    if (profile != null) {
      print('Имя: ${profile.name}');
      print('Всего пробуждений: ${profile.totalWakeUps}');
      print('Текущая серия: ${profile.currentStreak}');
      print('Процент успеха: ${profile.successRate.toStringAsFixed(1)}%');
    }
  }

  /// Пример: Создание будильника
  Future<void> exampleCreateAlarm(String userId) async {
    final alarm = Alarm(
      id: '', // ID будет сгенерирован автоматически
      time: DateTime(2024, 1, 1, 7, 30), // 7:30 утра
      label: 'Утренний будильник',
      isEnabled: true,
      repeatDays: [0, 1, 2, 3, 4], // Понедельник-Пятница
      voiceId: 'arnold',
      volume: 70,
    );

    final createdAlarm = await _service.createAlarm(alarm, userId);

    if (createdAlarm != null) {
      print('Будильник создан! ID: ${createdAlarm.id}');
      print('Время: ${createdAlarm.formattedTime}');
    }
  }

  /// Пример: Получение всех будильников
  Future<void> exampleGetAlarms(String userId) async {
    final alarms = await _service.getAlarms(userId);

    print('Всего будильников: ${alarms.length}');

    for (final alarm in alarms) {
      print('${alarm.formattedTime} - ${alarm.label} (${alarm.isEnabled ? "Вкл" : "Выкл"})');
    }
  }

  /// Пример: Обновление будильника
  Future<void> exampleUpdateAlarm(String alarmId) async {
    final success = await _service.updateAlarm(alarmId, {
      'label': 'Новое название',
      'volume': 80,
    });

    if (success) {
      print('Будильник обновлен!');
    }
  }

  /// Пример: Включение/выключение будильника
  Future<void> exampleToggleAlarm(String alarmId, bool isEnabled) async {
    final success = await _service.toggleAlarm(alarmId, isEnabled);

    if (success) {
      print('Будильник ${isEnabled ? "включен" : "выключен"}!');
    }
  }

  /// Пример: Удаление будильника
  Future<void> exampleDeleteAlarm(String alarmId) async {
    final success = await _service.deleteAlarm(alarmId);

    if (success) {
      print('Будильник удален!');
    }
  }

  /// Пример: Добавление записи о пробуждении
  Future<void> exampleAddWakeUpRecord(String userId, String alarmId) async {
    final record = WakeUpRecord(
      date: DateTime.now(),
      alarmTime: DateTime.now().subtract(const Duration(minutes: 2)),
      wakeUpTime: DateTime.now(),
      alarmId: alarmId,
      celebrityId: 'arnold',
      onTime: true,
    );

    final success = await _service.addWakeUpRecord(record, userId);

    if (success) {
      print('Запись о пробуждении добавлена!');
    }
  }

  /// Пример: Разблокировка достижения
  Future<void> exampleUnlockAchievement(String userId) async {
    final success = await _service.unlockAchievement(userId, 'first_wake');

    if (success) {
      print('Достижение разблокировано!');
    }
  }

  /// Пример: Разблокировка знаменитости
  Future<void> exampleUnlockCelebrity(String userId) async {
    final success = await _service.unlockCelebrity(userId, 'morgan_freeman');

    if (success) {
      print('Знаменитость разблокирована!');
    }
  }

  /// Пример: Получение списка разблокированных знаменитостей
  Future<void> exampleGetUnlockedCelebrities(String userId) async {
    final celebrities = await _service.getUnlockedCelebrities(userId);

    print('Разблокировано знаменитостей: ${celebrities.length}');

    for (final celebrity in celebrities) {
      print('- $celebrity');
    }
  }

  /// Пример: Подписка на изменения будильников в реальном времени
  void exampleSubscribeToAlarms(String userId) {
    final subscription = _service.subscribeToAlarms(userId, (alarms) {
      print('Будильники обновлены! Всего: ${alarms.length}');

      for (final alarm in alarms) {
        print('${alarm.formattedTime} - ${alarm.label}');
      }
    });

    // Для отписки позже:
    // subscription.unsubscribe();
  }

  /// Полный пример: Создание пользователя и будильника
  Future<void> fullExample(String userId, String userName) async {
    // 1. Создать профиль
    final profile = await _service.createUserProfile(
      userId: userId,
      name: userName,
    );
    if (profile == null) {
      print('Ошибка создания профиля');
      return;
    }

    print('Пользователь создан! ID: $userId');

    // 2. Разблокировать начальную знаменитость
    await _service.unlockCelebrity(userId, 'arnold');

    // 3. Создать будильник
    final alarm = Alarm(
      id: '',
      time: DateTime(2024, 1, 1, 6, 0),
      label: 'Подъем!',
      isEnabled: true,
      repeatDays: [0, 1, 2, 3, 4, 5, 6], // Каждый день
      voiceId: 'arnold',
      volume: 50,
    );

    final createdAlarm = await _service.createAlarm(alarm, userId);
    if (createdAlarm == null) {
      print('Ошибка создания будильника');
      return;
    }

    print('Будильник создан! ID: ${createdAlarm.id}');

    // 4. Добавить запись о пробуждении
    final record = WakeUpRecord(
      date: DateTime.now(),
      alarmTime: DateTime.now().subtract(const Duration(minutes: 5)),
      wakeUpTime: DateTime.now(),
      alarmId: createdAlarm.id,
      celebrityId: 'arnold',
      onTime: true,
    );

    await _service.addWakeUpRecord(record, userId);

    // 5. Разблокировать достижение
    await _service.unlockAchievement(userId, 'first_wake');

    // 6. Получить обновленный профиль
    final updatedProfile = await _service.getUserProfile(userId);

    if (updatedProfile != null) {
      print('\n=== Профиль пользователя ===');
      print('Имя: ${updatedProfile.name}');
      print('Всего пробуждений: ${updatedProfile.totalWakeUps}');
      print('Успешных пробуждений: ${updatedProfile.successfulWakeUps}');
      print('Текущая серия: ${updatedProfile.currentStreak}');
      print('Разблокировано достижений: ${updatedProfile.unlockedAchievementsCount}');
      print('Разблокировано знаменитостей: ${updatedProfile.unlockedCelebrities.length}');
    }
  }
}
