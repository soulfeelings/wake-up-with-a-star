import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';
import '../widgets/staggered_animation.dart';

class VoiceSelectionScreen extends StatefulWidget {
  final String selectedVoiceId;

  const VoiceSelectionScreen({
    super.key,
    required this.selectedVoiceId,
  });

  @override
  State<VoiceSelectionScreen> createState() => _VoiceSelectionScreenState();
}

class _VoiceSelectionScreenState extends State<VoiceSelectionScreen> {
  late String selectedId;

  @override
  void initState() {
    super.initState();
    selectedId = widget.selectedVoiceId;
  }

  @override
  Widget build(BuildContext context) {
    final groupedVoices = <String, List<CelebrityVoice>>{};
    for (var voice in celebrityVoices) {
      groupedVoices.putIfAbsent(voice.category, () => []).add(voice);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выберите звезду'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: groupedVoices.entries.expand((entry) {
          var itemIndex = 0;
          final items = <Widget>[
            StaggeredListAnimation(
              index: itemIndex++,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                child: Text(
                  entry.key,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.secondaryColor,
                      ),
                ),
              ),
            ),
          ];

          items.addAll(
            entry.value.map((voice) {
              return StaggeredListAnimation(
                index: itemIndex++,
                child: _VoiceCard(
                  voice: voice,
                  isSelected: voice.id == selectedId,
                  onTap: () {
                    setState(() {
                      selectedId = voice.id;
                    });
                    Navigator.pop(context, voice.id);
                  },
                ),
              );
            }),
          );

          items.add(const SizedBox(height: 8));
          return items;
        }).toList(),
      ),
    );
  }
}

class _VoiceCard extends StatefulWidget {
  final CelebrityVoice voice;
  final bool isSelected;
  final VoidCallback onTap;

  const _VoiceCard({
    required this.voice,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_VoiceCard> createState() => _VoiceCardState();
}

class _VoiceCardState extends State<_VoiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final freeAudioCount = widget.voice.audioVariants.where((v) => !v.isPremium).length;
    final premiumAudioCount = widget.voice.audioVariants.where((v) => v.isPremium).length;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        elevation: widget.isSelected ? 8 : 2,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _scaleController.forward(),
          onTapUp: (_) => _scaleController.reverse(),
          onTapCancel: () => _scaleController.reverse(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: widget.isSelected
                  ? Border.all(color: AppTheme.primaryColor, width: 2)
                  : null,
              gradient: widget.isSelected
                  ? LinearGradient(
                      colors: [
                        AppTheme.primaryColor.withOpacity(0.1),
                        AppTheme.cardColor,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
            ),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Верхняя часть - фото и основная информация
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Фото звезды
                    CelebrityAvatar(
                      imageUrl: widget.voice.imageUrl,
                      name: widget.voice.name,
                      size: 80,
                      showShimmer: false,
                    ),
                    const SizedBox(width: 16),
                    // Информация о звезде
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.voice.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.voice.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          // Время пробуждения
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Встаёт в ${widget.voice.wakeUpTime}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.isSelected)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: const Icon(
                              Icons.check_circle,
                              color: AppTheme.successColor,
                              size: 32,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              // Разделитель
              const Divider(height: 1, color: AppTheme.surfaceColor),
              // Аудио варианты
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Варианты звуков',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...widget.voice.audioVariants.take(3).map((audio) => _AudioChip(
                              audio: audio,
                            )),
                        if (premiumAudioCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.accentColor.withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.lock,
                                  size: 14,
                                  color: AppTheme.accentColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '+$premiumAudioCount платных',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.accentColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Кнопка подписки (если есть платный контент)
              if (premiumAudioCount > 0 && !widget.voice.hasSubscription)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Реализовать подписку
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Функция подписки скоро будет доступна!'),
                            backgroundColor: AppTheme.primaryColor,
                          ),
                        );
                      },
                      icon: const Icon(Icons.star, size: 20),
                      label: const Text('Подписаться на звезду'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _AudioChip extends StatelessWidget {
  final AudioVariant audio;

  const _AudioChip({required this.audio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: audio.isPremium
            ? AppTheme.warningColor.withOpacity(0.2)
            : AppTheme.successColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            audio.isPremium ? Icons.lock : Icons.volume_up,
            size: 14,
            color: audio.isPremium ? AppTheme.warningColor : AppTheme.successColor,
          ),
          const SizedBox(width: 4),
          Text(
            audio.title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: audio.isPremium ? AppTheme.warningColor : AppTheme.successColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
