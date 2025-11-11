import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';
import '../widgets/celebrity_voice_card.dart';

class VoiceSelectionScreen extends StatefulWidget {
  const VoiceSelectionScreen({Key? key}) : super(key: key);

  @override
  State<VoiceSelectionScreen> createState() => _VoiceSelectionScreenState();
}

class _VoiceSelectionScreenState extends State<VoiceSelectionScreen> {
  List<CelebrityVoice> celebrities = [];

  @override
  void initState() {
    super.initState();
    _loadCelebrities();
  }

  void _loadCelebrities() {
    // Sample data - replace with actual data loading
    celebrities = [
      CelebrityVoice(
        id: '1',
        name: 'Дуэйн Джонсон',
        photoUrl: 'https://images.unsplash.com/photo-1566492031773-4f4e44671857?w=800',
        wakeUpTime: '05:00',
        description: 'Актёр и бывший рестлер',
        freeSamples: [
          AudioSample(
            id: '1',
            title: 'Доброе утро, чемпион!',
            audioUrl: 'https://example.com/audio1.mp3',
            durationSeconds: 15,
          ),
          AudioSample(
            id: '2',
            title: 'Время тренировки!',
            audioUrl: 'https://example.com/audio2.mp3',
            durationSeconds: 12,
          ),
          AudioSample(
            id: '3',
            title: 'Вставай, рок зовёт!',
            audioUrl: 'https://example.com/audio3.mp3',
            durationSeconds: 18,
          ),
        ],
        totalSoundsCount: 25,
        isSubscribed: false,
        subscriptionPrice: 4.99,
      ),
      CelebrityVoice(
        id: '2',
        name: 'Морган Фриман',
        photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
        wakeUpTime: '06:30',
        description: 'Легендарный актёр с узнаваемым голосом',
        freeSamples: [
          AudioSample(
            id: '4',
            title: 'Приветствие нового дня',
            audioUrl: 'https://example.com/audio4.mp3',
            durationSeconds: 20,
          ),
          AudioSample(
            id: '5',
            title: 'Мудрость утра',
            audioUrl: 'https://example.com/audio5.mp3',
            durationSeconds: 25,
          ),
        ],
        totalSoundsCount: 30,
        isSubscribed: true,
        subscriptionPrice: 5.99,
      ),
      CelebrityVoice(
        id: '3',
        name: 'Арнольд Шварценеггер',
        photoUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=800',
        wakeUpTime: '05:30',
        description: 'Актёр, бодибилдер, мотиватор',
        freeSamples: [
          AudioSample(
            id: '6',
            title: 'Пора качаться!',
            audioUrl: 'https://example.com/audio6.mp3',
            durationSeconds: 14,
          ),
          AudioSample(
            id: '7',
            title: 'Железная мотивация',
            audioUrl: 'https://example.com/audio7.mp3',
            durationSeconds: 16,
          ),
          AudioSample(
            id: '8',
            title: 'Терминатор будит',
            audioUrl: 'https://example.com/audio8.mp3',
            durationSeconds: 13,
          ),
        ],
        totalSoundsCount: 20,
        isSubscribed: false,
        subscriptionPrice: 4.99,
      ),
    ];
    setState(() {});
  }

  void _handleSubscribe(CelebrityVoice celebrity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.star, color: Colors.amber.shade700),
            const SizedBox(width: 8),
            const Text('Подписка Premium'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Подписаться на ${celebrity.name}?',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildFeatureItem('Доступ ко всем ${celebrity.totalSoundsCount} звукам'),
            _buildFeatureItem('Эксклюзивные будильники'),
            _buildFeatureItem('Новые звуки каждый месяц'),
            _buildFeatureItem('Без рекламы'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Стоимость:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${celebrity.currency}${celebrity.subscriptionPrice.toStringAsFixed(2)}/мес',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processSubscription(celebrity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Подписаться'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _processSubscription(CelebrityVoice celebrity) {
    // TODO: Implement actual subscription logic
    setState(() {
      final index = celebrities.indexWhere((c) => c.id == celebrity.id);
      if (index != -1) {
        celebrities[index] = celebrity.copyWith(isSubscribed: true);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Подписка на ${celebrity.name} активирована!'),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Выбери голос звезды',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.deepPurple.shade400,
                Colors.blue.shade400,
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: celebrities.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: celebrities.length,
                itemBuilder: (context, index) {
                  final celebrity = celebrities[index];
                  return CelebrityVoiceCard(
                    celebrity: celebrity,
                    onSubscribe: () => _handleSubscribe(celebrity),
                  );
                },
              ),
      ),
    );
  }
}
