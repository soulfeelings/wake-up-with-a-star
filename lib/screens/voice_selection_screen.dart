import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';
import '../widgets/staggered_animation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/simple_auth_service.dart';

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
  final SimpleAuthService _authService = SimpleAuthService();
  bool _isAuthenticated = false;
  bool _hasPremium = false;

  @override
  void initState() {
    super.initState();
    selectedId = widget.selectedVoiceId;
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final userId = await _authService.getCurrentUserId();
    if (mounted) {
      setState(() {
        _isAuthenticated = userId != null;
        // TODO: Load actual premium status from user profile
        _hasPremium = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выберите звезду'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: celebrityVoices.length,
        itemBuilder: (context, index) {
          final voice = celebrityVoices[index];
          return StaggeredListAnimation(
            index: index,
            child: _VoiceCard(
              voice: voice,
              isSelected: voice.id == selectedId,
              hasPremium: _hasPremium,
              onTap: () {
                setState(() {
                  selectedId = voice.id;
                });
                Navigator.pop(context, voice.id);
              },
            ),
          );
        },
      ),
    );
  }
}

class _VoiceCard extends StatefulWidget {
  final CelebrityVoice voice;
  final bool isSelected;
  final bool hasPremium;
  final VoidCallback onTap;

  const _VoiceCard({
    required this.voice,
    required this.isSelected,
    required this.hasPremium,
    required this.onTap,
  });

  @override
  State<_VoiceCard> createState() => _VoiceCardState();
}

class _VoiceCardState extends State<_VoiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _playingAudioId;
  bool _isLoading = false;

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

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _playingAudioId = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio(AudioVariant audio) async {
    if (_playingAudioId == audio.id) {
      // Stop if already playing
      await _audioPlayer.stop();
      setState(() {
        _playingAudioId = null;
      });
    } else {
      // Play new audio
      setState(() {
        _isLoading = true;
      });

      try {
        await _audioPlayer.stop();
        // Воспроизводим аудио из assets
        await _audioPlayer.play(AssetSource(audio.audioPath.replaceFirst('assets/', '')));
        setState(() {
          _playingAudioId = audio.id;
          _isLoading = false;
        });

        // Для премиум треков без подписки - автоматически останавливаем через 10 секунд
        final isLocked = audio.isPremium && !widget.hasPremium;
        if (isLocked) {
          Future.delayed(const Duration(seconds: 10), () async {
            if (mounted && _playingAudioId == audio.id) {
              await _audioPlayer.stop();
              if (mounted) {
                setState(() {
                  _playingAudioId = null;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Превью закончилось. Оформите подписку для полного доступа!'),
                    backgroundColor: AppTheme.primaryColor,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            }
          });
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка воспроизведения: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  Widget _buildAudioTrackCard(AudioVariant audio) {
    final isPlaying = _playingAudioId == audio.id;
    final isLocked = audio.isPremium && !widget.hasPremium;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _playAudio(audio),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isPlaying
                  ? AppTheme.primaryColor.withOpacity(0.15)
                  : AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPlaying
                    ? AppTheme.primaryColor
                    : isLocked
                        ? Colors.amber.shade600.withOpacity(0.5)
                        : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                // Play/Stop button
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isLocked
                        ? Colors.amber.shade600.withOpacity(0.2)
                        : AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _isLoading && _playingAudioId == audio.id
                      ? const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.primaryColor),
                            ),
                          ),
                        )
                      : Icon(
                          isPlaying ? Icons.stop : Icons.play_arrow,
                          color: isLocked ? Colors.amber.shade600 : AppTheme.primaryColor,
                          size: 28,
                        ),
                ),
                const SizedBox(width: 16),

                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              audio.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          if (audio.isPremium)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.amber.shade600,
                                    Colors.orange.shade700,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'PRO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPlaying
                            ? (isLocked ? 'Воспроизводится превью (10 сек)...' : 'Воспроизводится...')
                            : (isLocked ? 'Нажмите для прослушивания превью' : 'Нажмите для прослушивания'),
                        style: TextStyle(
                          color: isPlaying
                              ? AppTheme.primaryColor
                              : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: isPlaying ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                          const SizedBox(height: 12),
                          // Время пробуждения - большое и белое
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.alarm,
                                  size: 28,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Встаёт в',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      widget.voice.wakeUpTime,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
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
              // Аудио варианты - увеличенные как на странице выбора аудио
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.audiotrack,
                          size: 20,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Аудиодорожки',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Показываем все аудиодорожки как карточки
                    ...widget.voice.audioVariants.map((audio) =>
                      _buildAudioTrackCard(audio)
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
