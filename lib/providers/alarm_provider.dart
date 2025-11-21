import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alarm.dart';
import '../services/simple_auth_service.dart';
import '../services/supabase_service.dart';
import '../services/alarm_scheduler_service.dart';

// Auth Service Provider
final authServiceProvider = Provider<SimpleAuthService>((ref) {
  return SimpleAuthService();
});

// Supabase Service Provider
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

// Alarm Scheduler Service Provider
final alarmSchedulerServiceProvider = Provider<AlarmSchedulerService>((ref) {
  return AlarmSchedulerService();
});

// Current User ID Provider
final currentUserIdProvider = FutureProvider<String?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUserId();
});

// Alarms State Notifier
class AlarmsNotifier extends StateNotifier<AsyncValue<List<Alarm>>> {
  final SupabaseService _supabaseService;
  final AlarmSchedulerService _alarmSchedulerService;
  final String? _userId;

  AlarmsNotifier(this._supabaseService, this._alarmSchedulerService, this._userId)
      : super(const AsyncValue.loading()) {
    loadAlarms();
  }

  Future<void> loadAlarms() async {
    if (_userId == null) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final alarms = await _supabaseService.getAlarms(_userId!);
      state = AsyncValue.data(alarms);

      // Schedule all enabled alarms
      for (var alarm in alarms) {
        if (alarm.isEnabled) {
          await _alarmSchedulerService.scheduleAlarm(alarm);
        }
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createAlarm(Alarm alarm) async {
    if (_userId == null) {
      print('Cannot create alarm: userId is null');
      return;
    }

    print('AlarmsNotifier: Creating alarm for user $_userId');
    try {
      final createdAlarm = await _supabaseService.createAlarm(alarm, _userId!);
      if (createdAlarm != null) {
        print('AlarmsNotifier: Alarm created successfully, scheduling...');
        // Schedule the alarm
        await _alarmSchedulerService.scheduleAlarm(createdAlarm);
        print('AlarmsNotifier: Alarm scheduled, loading alarms...');
        await loadAlarms();
        print('AlarmsNotifier: Alarms reloaded');
      } else {
        print('AlarmsNotifier: createdAlarm is null');
        throw Exception('Failed to create alarm');
      }
    } catch (e, stackTrace) {
      print('AlarmsNotifier: Error creating alarm: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> updateAlarm(String alarmId, Map<String, dynamic> updates) async {
    try {
      await _supabaseService.updateAlarm(alarmId, updates);
      await loadAlarms();
    } catch (e) {
      print('Error updating alarm: $e');
      rethrow;
    }
  }

  Future<void> deleteAlarm(String alarmId) async {
    try {
      await _supabaseService.deleteAlarm(alarmId);
      await _alarmSchedulerService.cancelAlarm(alarmId);
      await loadAlarms();
    } catch (e) {
      print('Error deleting alarm: $e');
      rethrow;
    }
  }

  Future<void> toggleAlarm(String alarmId, bool isEnabled) async {
    // Оптимистичное обновление - сразу обновляем UI
    state.whenData((alarms) {
      final updatedAlarms = alarms.map((alarm) {
        if (alarm.id == alarmId) {
          return alarm.copyWith(isEnabled: isEnabled);
        }
        return alarm;
      }).toList();

      state = AsyncValue.data(updatedAlarms);
    });

    try {
      // Обновляем в базе данных
      await _supabaseService.toggleAlarm(alarmId, isEnabled);

      // Обновляем планировщик будильников
      state.whenData((alarms) async {
        final alarm = alarms.firstWhere((a) => a.id == alarmId);
        if (isEnabled) {
          await _alarmSchedulerService.scheduleAlarm(alarm);
        } else {
          await _alarmSchedulerService.cancelAlarm(alarmId);
        }
      });
    } catch (e) {
      print('Error toggling alarm: $e');
      // При ошибке откатываем изменения
      await loadAlarms();
      rethrow;
    }
  }
}

// Alarms Provider
final alarmsProvider = StateNotifierProvider<AlarmsNotifier, AsyncValue<List<Alarm>>>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  final alarmSchedulerService = ref.watch(alarmSchedulerServiceProvider);
  final userIdAsync = ref.watch(currentUserIdProvider);

  return userIdAsync.when(
    data: (userId) => AlarmsNotifier(supabaseService, alarmSchedulerService, userId),
    loading: () => AlarmsNotifier(supabaseService, alarmSchedulerService, null),
    error: (_, __) => AlarmsNotifier(supabaseService, alarmSchedulerService, null),
  );
});
