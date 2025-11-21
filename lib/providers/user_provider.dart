import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../services/supabase_service.dart';
import 'alarm_provider.dart';

// User Profile State Notifier
class UserProfileNotifier extends StateNotifier<AsyncValue<UserProfile?>> {
  final SupabaseService _supabaseService;
  final String? _userId;

  UserProfileNotifier(this._supabaseService, this._userId)
      : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (_userId == null) {
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final profile = await _supabaseService.getUserProfile(_userId!);
      state = AsyncValue.data(profile);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> updates) async {
    if (_userId == null) return;

    try {
      await _supabaseService.updateUserProfile(_userId!, updates);
      await loadProfile();
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  Future<void> addWakeUpRecord(WakeUpRecord record) async {
    if (_userId == null) return;

    try {
      await _supabaseService.addWakeUpRecord(record, _userId!);
      await loadProfile();
    } catch (e) {
      print('Error adding wake up record: $e');
      rethrow;
    }
  }

  Future<void> unlockCelebrity(String celebrityId) async {
    if (_userId == null) return;

    try {
      await _supabaseService.unlockCelebrity(_userId!, celebrityId);
      await loadProfile();
    } catch (e) {
      print('Error unlocking celebrity: $e');
      rethrow;
    }
  }

  Future<void> unlockAchievement(String achievementId) async {
    if (_userId == null) return;

    try {
      await _supabaseService.unlockAchievement(_userId!, achievementId);
      await loadProfile();
    } catch (e) {
      print('Error unlocking achievement: $e');
      rethrow;
    }
  }
}

// User Profile Provider
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, AsyncValue<UserProfile?>>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  final userIdAsync = ref.watch(currentUserIdProvider);

  return userIdAsync.when(
    data: (userId) => UserProfileNotifier(supabaseService, userId),
    loading: () => UserProfileNotifier(supabaseService, null),
    error: (_, __) => UserProfileNotifier(supabaseService, null),
  );
});
