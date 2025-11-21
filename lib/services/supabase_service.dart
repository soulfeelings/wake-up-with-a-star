import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/alarm.dart';
import '../models/user_profile.dart';

class SupabaseService {
  final SupabaseClient _client = SupabaseConfig.client;

  // ==================== User Profile ====================

  /// Создать новый профиль пользователя
  Future<UserProfile?> createUserProfile({
    required String userId,
    required String name,
    String? avatarUrl,
  }) async {
    try {
      final response = await _client
          .from('user_profiles')
          .insert({
            'id': userId,
            'name': name,
            'avatar_url': avatarUrl ?? '',
          })
          .select()
          .single();

      return UserProfile.fromJson(response);
    } catch (e) {
      print('Error creating user profile: $e');
      return null;
    }
  }

  /// Получить профиль пользователя по ID
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      // Попытка получить профиль
      final profileResponse = await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      // Если профиля нет - создаём его
      if (profileResponse == null) {
        print('Profile not found, creating new profile for user: $userId');

        // Получаем email из auth
        final user = _client.auth.currentUser;
        final name = user?.email?.split('@')[0] ?? 'Пользователь';

        try {
          final newProfile = await createUserProfile(
            userId: userId,
            name: name,
          );

          if (newProfile != null) {
            // Разблокировать первую знаменитость (игнорируем ошибку дубликата)
            try {
              await unlockCelebrity(userId, 'arnold');
            } catch (e) {
              print('Arnold already unlocked or error: $e');
            }

            return newProfile;
          }
        } catch (e) {
          print('Error creating profile (might already exist): $e');
          // Попытаемся получить профиль еще раз
          final retryResponse = await _client
              .from('user_profiles')
              .select()
              .eq('id', userId)
              .maybeSingle();

          if (retryResponse == null) {
            print('Failed to get profile after creation attempt');
            return null;
          }
          // Продолжаем с полученным профилем
        }
      }

      final profileData = profileResponse ?? await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();

      // Получить разблокированных знаменитостей
      final celebritiesResponse = await _client
          .from('unlocked_celebrities')
          .select('celebrity_id')
          .eq('user_id', userId);

      final unlockedCelebrities = (celebritiesResponse as List)
          .map((e) => e['celebrity_id'] as String)
          .toList();

      // Получить все достижения
      final achievementsResponse = await _client
          .from('achievements')
          .select();

      // Если достижений нет в БД - вернуть пустой список
      if (achievementsResponse == null || (achievementsResponse as List).isEmpty) {
        print('Warning: No achievements found in database');
        return UserProfile.fromJson(
          profileData,
          unlockedCelebrities: unlockedCelebrities,
          achievements: [],
          wakeUpHistory: [],
        );
      }

      // Получить разблокированные достижения пользователя
      final userAchievementsResponse = await _client
          .from('user_achievements')
          .select()
          .eq('user_id', userId);

      final Map<String, DateTime> unlockedAchievementsMap = {
        for (var ua in (userAchievementsResponse as List))
          ua['achievement_id'] as String: DateTime.parse(ua['unlocked_date'] as String)
      };

      final achievements = (achievementsResponse as List).map((a) {
        final achievementId = a['id'] as String;
        final isUnlocked = unlockedAchievementsMap.containsKey(achievementId);
        return Achievement.fromJson(
          a,
          isUnlocked: isUnlocked,
          unlockedDate: unlockedAchievementsMap[achievementId],
        );
      }).toList();

      // Получить историю пробуждений
      final wakeUpResponse = await _client
          .from('wake_up_records')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false)
          .limit(30);

      final wakeUpHistory = (wakeUpResponse as List)
          .map((w) => WakeUpRecord.fromJson(w))
          .toList();

      return UserProfile.fromJson(
        profileData,
        unlockedCelebrities: unlockedCelebrities,
        achievements: achievements,
        wakeUpHistory: wakeUpHistory,
      );
    } catch (e, stackTrace) {
      print('Error getting user profile: $e');
      print('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Обновить профиль пользователя
  Future<bool> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _client
          .from('user_profiles')
          .update(updates)
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // ==================== Alarms ====================

  /// Получить все будильники пользователя
  Future<List<Alarm>> getAlarms(String userId) async {
    try {
      final response = await _client
          .from('alarms')
          .select()
          .eq('user_id', userId)
          .order('time');

      return (response as List)
          .map((json) => Alarm.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting alarms: $e');
      return [];
    }
  }

  /// Создать новый будильник
  Future<Alarm?> createAlarm(Alarm alarm, String userId) async {
    try {
      final alarmData = alarm.toJson();
      alarmData['user_id'] = userId;
      alarmData.remove('id'); // Позволяем базе сгенерировать ID

      print('Creating alarm with data: $alarmData');

      final response = await _client
          .from('alarms')
          .insert(alarmData)
          .select()
          .single();

      print('Alarm created successfully: $response');
      return Alarm.fromJson(response);
    } catch (e, stackTrace) {
      print('Error creating alarm: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Выбрасываем ошибку дальше
    }
  }

  /// Обновить будильник
  Future<bool> updateAlarm(String alarmId, Map<String, dynamic> updates) async {
    try {
      await _client
          .from('alarms')
          .update(updates)
          .eq('id', alarmId);
      return true;
    } catch (e) {
      print('Error updating alarm: $e');
      return false;
    }
  }

  /// Удалить будильник
  Future<bool> deleteAlarm(String alarmId) async {
    try {
      await _client
          .from('alarms')
          .delete()
          .eq('id', alarmId);
      return true;
    } catch (e) {
      print('Error deleting alarm: $e');
      return false;
    }
  }

  /// Включить/выключить будильник
  Future<bool> toggleAlarm(String alarmId, bool isEnabled) async {
    return await updateAlarm(alarmId, {'is_enabled': isEnabled});
  }

  // ==================== Wake Up Records ====================

  /// Добавить запись о пробуждении
  Future<bool> addWakeUpRecord(WakeUpRecord record, String userId) async {
    try {
      final recordData = record.toJson();
      recordData['user_id'] = userId;

      await _client
          .from('wake_up_records')
          .insert(recordData);

      // Обновить статистику пользователя
      final profile = await getUserProfile(userId);
      if (profile != null) {
        await updateUserProfile(userId, {
          'total_wake_ups': profile.totalWakeUps + 1,
          'successful_wake_ups': profile.successfulWakeUps + (record.onTime ? 1 : 0),
        });
      }

      return true;
    } catch (e) {
      print('Error adding wake up record: $e');
      return false;
    }
  }

  // ==================== Achievements ====================

  /// Разблокировать достижение
  Future<bool> unlockAchievement(String userId, String achievementId) async {
    try {
      await _client
          .from('user_achievements')
          .insert({
            'user_id': userId,
            'achievement_id': achievementId,
          });
      return true;
    } catch (e) {
      print('Error unlocking achievement: $e');
      return false;
    }
  }

  // ==================== Celebrities ====================

  /// Разблокировать знаменитость
  Future<bool> unlockCelebrity(String userId, String celebrityId) async {
    try {
      await _client
          .from('unlocked_celebrities')
          .insert({
            'user_id': userId,
            'celebrity_id': celebrityId,
          });
      return true;
    } catch (e) {
      print('Error unlocking celebrity: $e');
      return false;
    }
  }

  /// Получить список разблокированных знаменитостей
  Future<List<String>> getUnlockedCelebrities(String userId) async {
    try {
      final response = await _client
          .from('unlocked_celebrities')
          .select('celebrity_id')
          .eq('user_id', userId);

      return (response as List)
          .map((e) => e['celebrity_id'] as String)
          .toList();
    } catch (e) {
      print('Error getting unlocked celebrities: $e');
      return [];
    }
  }

  // ==================== Real-time Subscriptions ====================

  /// Подписка на изменения будильников
  // TODO: Fix Postgrest types after Supabase update
  /*
  RealtimeChannel subscribeToAlarms(String userId, Function(List<Alarm>) onAlarmsChanged) {
    return _client
        .channel('alarms:$userId')
        .onPostgresChanges(
          event: PostgrestChangeEvent.all,
          schema: 'public',
          table: 'alarms',
          filter: PostgrestChangeFilter(
            type: PostgrestChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) async {
            final alarms = await getAlarms(userId);
            onAlarmsChanged(alarms);
          },
        )
        .subscribe();
  }
  */
}
