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
}

// Список доступных голосов знаменитостей
final List<CelebrityVoice> celebrityVoices = [
  CelebrityVoice(
    id: 'morgan_freeman',
    name: 'Morgan Freeman',
    imageUrl: '🎭',
    description: 'Спокойный и вдохновляющий голос',
    category: 'Актёры',
  ),
  CelebrityVoice(
    id: 'arnold',
    name: 'Arnold Schwarzenegger',
    imageUrl: '💪',
    description: 'Мотивирующий и энергичный',
    category: 'Актёры',
  ),
  CelebrityVoice(
    id: 'elon_musk',
    name: 'Elon Musk',
    imageUrl: '🚀',
    description: 'Инновационный и футуристичный',
    category: 'Предприниматели',
  ),
  CelebrityVoice(
    id: 'oprah',
    name: 'Oprah Winfrey',
    imageUrl: '⭐',
    description: 'Тёплый и поддерживающий',
    category: 'Телеведущие',
  ),
  CelebrityVoice(
    id: 'david_attenborough',
    name: 'David Attenborough',
    imageUrl: '🌍',
    description: 'Природный и умиротворяющий',
    category: 'Телеведущие',
  ),
  CelebrityVoice(
    id: 'snoop_dogg',
    name: 'Snoop Dogg',
    imageUrl: '🎤',
    description: 'Расслабленный и крутой',
    category: 'Музыканты',
  ),
];
