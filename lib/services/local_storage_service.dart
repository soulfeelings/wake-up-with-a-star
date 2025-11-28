import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alarm.dart';

/// Сервис для локального хранения будильников (для неавторизованных пользователей)
class LocalStorageService {
  static const String _alarmsKey = 'local_alarms';

  /// Получить все будильники из локального хранилища
  Future<List<Alarm>> getAlarms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alarmsJson = prefs.getString(_alarmsKey);

      if (alarmsJson == null) {
        return [];
      }

      final List<dynamic> alarmsList = json.decode(alarmsJson);
      return alarmsList.map((json) => Alarm.fromJson(json)).toList();
    } catch (e) {
      print('Error loading local alarms: $e');
      return [];
    }
  }

  /// Сохранить будильники в локальное хранилище
  Future<void> saveAlarms(List<Alarm> alarms) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alarmsJson = json.encode(alarms.map((a) => a.toJson()).toList());
      await prefs.setString(_alarmsKey, alarmsJson);
    } catch (e) {
      print('Error saving local alarms: $e');
    }
  }

  /// Создать новый будильник
  Future<Alarm> createAlarm(Alarm alarm) async {
    final alarms = await getAlarms();

    // Генерируем ID для локального будильника
    final newAlarm = alarm.copyWith(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
    );

    alarms.add(newAlarm);
    await saveAlarms(alarms);

    return newAlarm;
  }

  /// Обновить будильник
  Future<void> updateAlarm(String alarmId, Map<String, dynamic> updates) async {
    final alarms = await getAlarms();
    final index = alarms.indexWhere((a) => a.id == alarmId);

    if (index != -1) {
      // Парсим время если оно пришло как строка
      DateTime? parsedTime;
      if (updates['time'] != null) {
        if (updates['time'] is String) {
          final timeString = updates['time'] as String;
          final timeParts = timeString.split(':');
          final now = DateTime.now();
          parsedTime = DateTime(
            now.year, now.month, now.day,
            int.parse(timeParts[0]),
            int.parse(timeParts[1])
          );
        } else if (updates['time'] is DateTime) {
          parsedTime = updates['time'] as DateTime;
        }
      }

      final updatedAlarm = alarms[index].copyWith(
        time: parsedTime ?? alarms[index].time,
        isEnabled: updates['is_enabled'] ?? alarms[index].isEnabled,
        voiceId: updates['voice_id'] ?? alarms[index].voiceId,
        audioVariantId: updates['audio_variant_id'] ?? alarms[index].audioVariantId,
        label: updates['label'] ?? alarms[index].label,
        repeatDays: updates['repeat_days'] ?? alarms[index].repeatDays,
        volume: updates['volume'] ?? alarms[index].volume,
      );

      alarms[index] = updatedAlarm;
      await saveAlarms(alarms);
    }
  }

  /// Удалить будильник
  Future<void> deleteAlarm(String alarmId) async {
    final alarms = await getAlarms();
    alarms.removeWhere((a) => a.id == alarmId);
    await saveAlarms(alarms);
  }

  /// Переключить состояние будильника
  Future<void> toggleAlarm(String alarmId, bool isEnabled) async {
    await updateAlarm(alarmId, {'is_enabled': isEnabled});
  }

  /// Очистить все локальные будильники
  Future<void> clearAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_alarmsKey);
  }

  /// Мигрировать локальные будильники в Supabase при входе пользователя
  Future<List<Alarm>> getAlarmsForMigration() async {
    return await getAlarms();
  }
}
