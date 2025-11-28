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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'required_count': requiredCount,
      'category': category,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json, {bool isUnlocked = false, DateTime? unlockedDate}) {
    return Achievement(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      requiredCount: json['required_count'] as int,
      category: json['category'] as String,
      isUnlocked: isUnlocked,
      unlockedDate: unlockedDate,
    );
  }
}

class WakeUpRecord {
  final String? id;
  final String? userId;
  final DateTime date;
  final DateTime alarmTime;
  final DateTime wakeUpTime;
  final String alarmId;
  final String celebrityId;
  final bool onTime;

  const WakeUpRecord({
    this.id,
    this.userId,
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'alarm_time': alarmTime.toIso8601String(),
      'wake_up_time': wakeUpTime.toIso8601String(),
      'alarm_id': alarmId,
      'celebrity_id': celebrityId,
      'on_time': onTime,
    };
  }

  factory WakeUpRecord.fromJson(Map<String, dynamic> json) {
    return WakeUpRecord(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      date: DateTime.parse(json['date'] as String),
      alarmTime: DateTime.parse(json['alarm_time'] as String),
      wakeUpTime: DateTime.parse(json['wake_up_time'] as String),
      alarmId: json['alarm_id'] as String,
      celebrityId: json['celebrity_id'] as String,
      onTime: json['on_time'] as bool,
    );
  }
}

class UserProfile {
  final String? id;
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
    this.id,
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
    return achievements.where((achievement) => achievement.isUnlocked).length;
  }

  List<Achievement> get recentAchievements {
    return achievements
        .where((achievement) => achievement.isUnlocked)
        .toList()
      ..sort((a, b) => b.unlockedDate!.compareTo(a.unlockedDate!));
  }

  UserProfile copyWith({
    String? id,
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
      id: id ?? this.id,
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar_url': avatarUrl,
      'join_date': joinDate.toIso8601String(),
      'total_wake_ups': totalWakeUps,
      'successful_wake_ups': successfulWakeUps,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'current_subscription_id': currentSubscriptionId,
    };
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    List<String>? unlockedCelebrities,
    List<Achievement>? achievements,
    List<WakeUpRecord>? wakeUpHistory,
  }) {
    return UserProfile(
      id: json['id'] as String?,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String? ?? '',
      joinDate: DateTime.parse(json['join_date'] as String),
      totalWakeUps: json['total_wake_ups'] as int? ?? 0,
      successfulWakeUps: json['successful_wake_ups'] as int? ?? 0,
      currentStreak: json['current_streak'] as int? ?? 0,
      longestStreak: json['longest_streak'] as int? ?? 0,
      unlockedCelebrities: unlockedCelebrities ?? [],
      achievements: achievements ?? [],
      wakeUpHistory: wakeUpHistory ?? [],
      currentSubscriptionId: json['current_subscription_id'] as String?,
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
  const Achievement(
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
  const Achievement(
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
  const Achievement(
    id: 'all_celebrities',
    name: 'Фанат звезд',
    description: 'Разблокировали всех знаменитостей',
    icon: '🌟',
    requiredCount: 10,
    category: 'Коллекции',
  ),
  const Achievement(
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
