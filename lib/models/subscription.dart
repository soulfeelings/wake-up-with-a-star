class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final double price;
  final String period;
  final List<String> features;
  final bool isPopular;
  final String? discount;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.period,
    required this.features,
    this.isPopular = false,
    this.discount,
  });
}

final List<SubscriptionPlan> subscriptionPlans = [
  const SubscriptionPlan(
    id: 'basic',
    name: 'Базовый',
    description: 'Идеально для начала',
    price: 0,
    period: 'навсегда',
    features: [
      '3 голоса знаменитостей',
      'Базовые аудио-сообщения',
      'Стандартные будильники',
      'Статистика подъемов',
    ],
  ),
  const SubscriptionPlan(
    id: 'premium',
    name: 'Премиум',
    description: 'Самый популярный',
    price: 299,
    period: 'месяц',
    isPopular: true,
    features: [
      'Все голоса знаменитостей',
      'Эксклюзивные аудио',
      'Персональные сообщения',
      'Расширенная статистика',
      'Достижения и награды',
      'Без рекламы',
    ],
  ),
  const SubscriptionPlan(
    id: 'yearly',
    name: 'Годовой',
    description: 'Максимальная выгода',
    price: 2990,
    period: 'год',
    discount: 'Скидка 17%',
    features: [
      'Все преимущества Премиум',
      'Приоритетная поддержка',
      'Ранний доступ к новым голосам',
      'Специальные мероприятия',
      'Подарочные коды для друзей',
    ],
  ),
];

class UserSubscription {
  final String planId;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final List<String> unlockedCelebrities;

  const UserSubscription({
    required this.planId,
    required this.startDate,
    this.endDate,
    required this.isActive,
    required this.unlockedCelebrities,
  });

  UserSubscription copyWith({
    String? planId,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    List<String>? unlockedCelebrities,
  }) {
    return UserSubscription(
      planId: planId ?? this.planId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      unlockedCelebrities: unlockedCelebrities ?? this.unlockedCelebrities,
    );
  }
}
