import 'package:flutter/material.dart';

class AudioVariant {
  final String id;
  final String title;
  final String audioPath;
  final bool isPremium;

  const AudioVariant({
    required this.id,
    required this.title,
    required this.audioPath,
    required this.isPremium,
  });
}

class CelebrityVoice {
  final String id;
  final String name;
  final String imageUrl;
  final String description;
  final String category;
  final String wakeUpTime;
  final List<AudioVariant> audioVariants;
  final bool hasSubscription;

  const CelebrityVoice({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.category,
    required this.wakeUpTime,
    required this.audioVariants,
    this.hasSubscription = false,
  });

  /// Parse wakeUpTime string (e.g. "06:00") to TimeOfDay
  TimeOfDay get wakeUpTimeOfDay {
    final parts = wakeUpTime.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// Get DateTime for today with celebrity's wake time
  DateTime get todayWakeUpDateTime {
    final now = DateTime.now();
    final time = wakeUpTimeOfDay;
    return DateTime(now.year, now.month, now.day, time.hour, time.minute);
  }
}

/// Helper to find celebrity by ID
CelebrityVoice? getCelebrityById(String id) {
  try {
    return celebrityVoices.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
}

// Список доступных голосов знаменитостей
final List<CelebrityVoice> celebrityVoices = [
  CelebrityVoice(
    id: 'morgan_freeman',
    name: 'Morgan Freeman',
    imageUrl: 'assets/image/freeman.jpg',
    description: 'Спокойный и вдохновляющий голос',
    category: 'Актёры',
    wakeUpTime: '06:00',
    audioVariants: [
      AudioVariant(
        id: 'morgan_1',
        title: 'Доброе утро',
        audioPath: 'assets/audio/morgan_morning.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'morgan_2',
        title: 'Время вставать',
        audioPath: 'assets/audio/morgan_wakeup.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'morgan_3',
        title: 'Мотивация на день',
        audioPath: 'assets/audio/morgan_motivation.mp3',
        isPremium: true,
      ),
      AudioVariant(
        id: 'morgan_4',
        title: 'История успеха',
        audioPath: 'assets/audio/morgan_story.mp3',
        isPremium: true,
      ),
    ],
  ),
  CelebrityVoice(
    id: 'arnold',
    name: 'Arnold Schwarzenegger',
    imageUrl: 'assets/image/arnold.jpg',
    description: 'Мотивирующий и энергичный',
    category: 'Актёры',
    wakeUpTime: '05:30',
    audioVariants: [
      AudioVariant(
        id: 'arnold_1',
        title: 'Вставай, чемпион!',
        audioPath: 'assets/audio/arnold_champion.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'arnold_2',
        title: 'Время тренировки',
        audioPath: 'assets/audio/arnold_workout.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'arnold_3',
        title: 'Никогда не сдавайся',
        audioPath: 'assets/audio/arnold_never_give_up.mp3',
        isPremium: true,
      ),
    ],
  ),
  CelebrityVoice(
    id: 'elon_musk',
    name: 'Elon Musk',
    imageUrl: 'assets/image/mask.jpg',
    description: 'Инновационный и футуристичный',
    category: 'Предприниматели',
    wakeUpTime: '06:30',
    audioVariants: [
      AudioVariant(
        id: 'elon_1',
        title: 'Время менять мир',
        audioPath: 'assets/audio/elon_change_world.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'elon_2',
        title: 'Инновации ждут',
        audioPath: 'assets/audio/elon_innovation.mp3',
        isPremium: true,
      ),
      AudioVariant(
        id: 'elon_3',
        title: 'На Марс!',
        audioPath: 'assets/audio/elon_mars.mp3',
        isPremium: true,
      ),
    ],
  ),
  CelebrityVoice(
    id: 'oprah',
    name: 'Oprah Winfrey',
    imageUrl: 'assets/image/oprah.jpg',
    description: 'Тёплый и поддерживающий',
    category: 'Телеведущие',
    wakeUpTime: '06:15',
    audioVariants: [
      AudioVariant(
        id: 'oprah_1',
        title: 'Прекрасное утро',
        audioPath: 'assets/audio/oprah_beautiful_morning.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'oprah_2',
        title: 'Ты можешь всё',
        audioPath: 'assets/audio/oprah_you_can.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'oprah_3',
        title: 'Благодарность',
        audioPath: 'assets/audio/oprah_gratitude.mp3',
        isPremium: true,
      ),
    ],
  ),
  CelebrityVoice(
    id: 'david_attenborough',
    name: 'David Attenborough',
    imageUrl: 'assets/image/david.jpg',
    description: 'Природный и умиротворяющий',
    category: 'Телеведущие',
    wakeUpTime: '07:00',
    audioVariants: [
      AudioVariant(
        id: 'david_1',
        title: 'Природа пробуждается',
        audioPath: 'assets/audio/david_nature.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'david_2',
        title: 'Рассвет в саванне',
        audioPath: 'assets/audio/david_savanna.mp3',
        isPremium: true,
      ),
      AudioVariant(
        id: 'david_3',
        title: 'Пение птиц',
        audioPath: 'assets/audio/david_birds.mp3',
        isPremium: true,
      ),
    ],
  ),
  CelebrityVoice(
    id: 'snoop_dogg',
    name: 'Snoop Dogg',
    imageUrl: 'assets/image/snoop.jpg',
    description: 'Расслабленный и крутой',
    category: 'Музыканты',
    wakeUpTime: '09:00',
    audioVariants: [
      AudioVariant(
        id: 'snoop_1',
        title: 'Yo, вставай!',
        audioPath: 'assets/audio/snoop_wakeup.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'snoop_2',
        title: 'Рэп утро',
        audioPath: 'assets/audio/snoop_rap.mp3',
        isPremium: false,
      ),
      AudioVariant(
        id: 'snoop_3',
        title: 'Gin and Juice Morning',
        audioPath: 'assets/audio/snoop_gin.mp3',
        isPremium: true,
      ),
    ],
  ),
];
