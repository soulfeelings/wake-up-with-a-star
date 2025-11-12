class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int requiredCount;
  final String category;
  final bool isUnlocked;
  final DateTime? unlockedDate;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requiredCount,
    required this.category,
    this.isUnlocked = false,
    this.unlockedDate,
  });

  Achievement copyWith({
    bool? isUnlocked,
    DateTime? unlockedDate,
  }) {
    return Achievement(
      id: id,
      name: name,
      description: description,
      icon: icon,
      requiredCount: requiredCount,
      category: category,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedDate: unlockedDate ?? this.unlockedDate,
    );
  }
}

class WakeUpRecord {
  final DateTime date;
  final DateTime alarmTime;
  final DateTime wakeUpTime;
  final String alarmId;
  final String celebrityId;
  final bool onTime;

  const WakeUpRecord({
    required this.date,
    required this.alarmTime,
    required this.wakeUpTime,
    required this.alarmId,
    required this.celebrityId,
    required this.onTime,
  });

  int get delayMinutes {
    return wakeUpTime.difference(alarmTime).inMinutes;
  }
}

class UserProfile {
  final String name;
  final String avatarUrl;
  final DateTime joinDate;
  final int totalWakeUps;
  final int successfulWakeUps;
  final int currentStreak;
  final int longestStreak;
  final List<String> unlockedCelebrities;
  final List<Achievement> achievements;
  final List<WakeUpRecord> wakeUpHistory;
  final String? currentSubscriptionId;

  const UserProfile({
    required this.name,
    required this.avatarUrl,
    required this.joinDate,
    required this.totalWakeUps,
    required this.successfulWakeUps,
    required this.currentStreak,
    required this.longestStreak,
    required this.unlockedCelebrities,
    required this.achievements,
    required this.wakeUpHistory,
    this.currentSubscriptionId,
  });

  double get successRate {
    if (totalWakeUps == 0) return 0;
    return (successfulWakeUps / totalWakeUps * 100);
  }

  int get unlockedAchievementsCount {
    return achievements.where((a) => a.isUnlocked).length;
  }

  List<Achievement> get recentAchievements {
    return achievements
        .where((a) => a.isUnlocked)
        .toList()
      ..sort((a, b) => b.unlockedDate!.compareTo(a.unlockedDate!));
  }

  UserProfile copyWith({
    String? name,
    String? avatarUrl,
    DateTime? joinDate,
    int? totalWakeUps,
    int? successfulWakeUps,
    int? currentStreak,
    int? longestStreak,
    List<String>? unlockedCelebrities,
    List<Achievement>? achievements,
    List<WakeUpRecord>? wakeUpHistory,
    String? currentSubscriptionId,
  }) {
    return UserProfile(
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      joinDate: joinDate ?? this.joinDate,
      totalWakeUps: totalWakeUps ?? this.totalWakeUps,
      successfulWakeUps: successfulWakeUps ?? this.successfulWakeUps,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      unlockedCelebrities: unlockedCelebrities ?? this.unlockedCelebrities,
      achievements: achievements ?? this.achievements,
      wakeUpHistory: wakeUpHistory ?? this.wakeUpHistory,
      currentSubscriptionId: currentSubscriptionId ?? this.currentSubscriptionId,
    );
  }
}

// Список доступных достижений
final List<Achievement> allAchievements = [
  Achievement(
    id: 'first_wake',
    name: 'Первый шаг',
    description: 'Проснулись по будильнику впервые',
    icon: '🌅',
    requiredCount: 1,
    category: 'Начало',
    isUnlocked: true,
    unlockedDate: DateTime(2024, 11, 1),
  ),
  Achievement(
    id: 'streak_7',
    name: 'Неделя силы',
    description: 'Просыпались вовремя 7 дней подряд',
    icon: '🔥',
    requiredCount: 7,
    category: 'Серии',
    isUnlocked: true,
    unlockedDate: DateTime(2024, 11, 8),
  ),
  Achievement(
    id: 'streak_30',
    name: 'Месяц дисциплины',
    description: 'Просыпались вовремя 30 дней подряд',
    icon: '💪',
    requiredCount: 30,
    category: 'Серии',
  ),
  Achievement(
    id: 'early_bird',
    name: 'Ранняя пташка',
    description: 'Проснулись до 6:00 утра',
    icon: '🐦',
    requiredCount: 1,
    category: 'Специальные',
    isUnlocked: true,
    unlockedDate: DateTime(2024, 11, 5),
  ),
  Achievement(
    id: 'perfect_week',
    name: 'Идеальная неделя',
    description: 'Ни разу не отложили будильник за неделю',
    icon: '⭐',
    requiredCount: 7,
    category: 'Специальные',
  ),
  Achievement(
    id: 'celebrity_collector',
    name: 'Коллекционер',
    description: 'Разблокировали 5 знаменитостей',
    icon: '🎭',
    requiredCount: 5,
    category: 'Коллекции',
    isUnlocked: true,
    unlockedDate: DateTime(2024, 11, 10),
  ),
  Achievement(
    id: 'all_celebrities',
    name: 'Фанат звезд',
    description: 'Разблокировали всех знаменитостей',
    icon: '🌟',
    requiredCount: 10,
    category: 'Коллекции',
  ),
  Achievement(
    id: 'wakeup_100',
    name: 'Центурион',
    description: '100 успешных подъемов',
    icon: '💯',
    requiredCount: 100,
    category: 'Подъемы',
  ),
  Achievement(
    id: 'supporter',
    name: 'Сторонник',
    description: 'Оформили премиум подписку',
    icon: '👑',
    requiredCount: 1,
    category: 'Премиум',
    isUnlocked: true,
    unlockedDate: DateTime(2024, 11, 3),
  ),
];

// Пример профиля пользователя
final UserProfile mockUserProfile = UserProfile(
  name: 'Александр',
  avatarUrl: '',
  joinDate: DateTime(2024, 10, 1),
  totalWakeUps: 42,
  successfulWakeUps: 38,
  currentStreak: 7,
  longestStreak: 12,
  unlockedCelebrities: [
    'arnold',
    'morgan_freeman',
    'elon_musk',
    'oprah',
    'david_attenborough',
  ],
  achievements: allAchievements,
  wakeUpHistory: [
    WakeUpRecord(
      date: DateTime.now().subtract(const Duration(days: 0)),
      alarmTime: DateTime.now().subtract(const Duration(days: 0, hours: 16, minutes: 30)),
      wakeUpTime: DateTime.now().subtract(const Duration(days: 0, hours: 16, minutes: 28)),
      alarmId: '1',
      celebrityId: 'arnold',
      onTime: true,
    ),
    WakeUpRecord(
      date: DateTime.now().subtract(const Duration(days: 1)),
      alarmTime: DateTime.now().subtract(const Duration(days: 1, hours: 16, minutes: 30)),
      wakeUpTime: DateTime.now().subtract(const Duration(days: 1, hours: 16, minutes: 32)),
      alarmId: '1',
      celebrityId: 'morgan_freeman',
      onTime: true,
    ),
    WakeUpRecord(
      date: DateTime.now().subtract(const Duration(days: 2)),
      alarmTime: DateTime.now().subtract(const Duration(days: 2, hours: 16, minutes: 30)),
      wakeUpTime: DateTime.now().subtract(const Duration(days: 2, hours: 16, minutes: 45)),
      alarmId: '1',
      celebrityId: 'arnold',
      onTime: false,
    ),
  ],
  currentSubscriptionId: 'premium',
);
