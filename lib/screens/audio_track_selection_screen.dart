import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';
import '../services/simple_auth_service.dart';

class AudioTrackSelectionScreen extends StatefulWidget {
  final CelebrityVoice celebrity;
  final String? selectedAudioVariantId;
  final bool hasPremium;

  const AudioTrackSelectionScreen({
    super.key,
    required this.celebrity,
    this.selectedAudioVariantId,
    this.hasPremium = false,
  });

  @override
  State<AudioTrackSelectionScreen> createState() => _AudioTrackSelectionScreenState();
}

class _AudioTrackSelectionScreenState extends State<AudioTrackSelectionScreen> {
  final SimpleAuthService _authService = SimpleAuthService();
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final userId = await _authService.getCurrentUserId();
    if (mounted) {
      setState(() {
        _isAuthenticated = userId != null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Аудио: ${widget.celebrity.name}'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.celebrity.audioVariants.length,
        itemBuilder: (context, index) {
          final variant = widget.celebrity.audioVariants[index];
          final isSelected = variant.id == widget.selectedAudioVariantId;
          final isLocked = variant.isPremium && !widget.hasPremium;

          return _buildAudioTrackCard(
            context,
            variant,
            isSelected,
            isLocked,
          );
        },
      ),
    );
  }

  Widget _buildAudioTrackCard(
    BuildContext context,
    AudioVariant variant,
    bool isSelected,
    bool isLocked,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.2)
              : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : isLocked
                    ? Colors.amber.shade600.withOpacity(0.5)
                    : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            // Play button - ВСЕГДА доступен (клик не закрывает экран)
            _AudioPlayButton(
              variant: variant,
              isLocked: isLocked,
            ),
            const SizedBox(width: 16),

            // Track info - клик закрывает экран или показывает диалог
            Expanded(
              child: InkWell(
                onTap: isLocked
                    ? () => _showPremiumDialog(context)
                    : () => Navigator.pop(context, variant.id),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              variant.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isLocked
                                        ? AppTheme.textSecondary
                                        : AppTheme.textPrimary,
                                  ),
                            ),
                          ),
                          if (variant.isPremium)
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
                        isLocked
                            ? 'Нажмите для прослушивания (только превью)'
                            : 'Нажмите для выбора',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Selected indicator
            if (isSelected)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.check_circle,
                  color: AppTheme.successColor,
                  size: 28,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showPremiumDialog(BuildContext context) {
    final String title = _isAuthenticated
        ? 'Premium контент'
        : 'Требуется авторизация';
    final String message = _isAuthenticated
        ? 'Этот трек доступен только для подписчиков Premium. Оформите подписку, чтобы получить доступ ко всем аудиодорожкам.'
        : 'Оформите подписку или войдите в аккаунт, чтобы получить доступ к премиум аудиодорожкам.';
    final String buttonText = _isAuthenticated ? 'Подписаться' : 'Войти';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(
              _isAuthenticated ? Icons.star : Icons.lock_person,
              color: Colors.amber.shade600,
            ),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 64,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (!_isAuthenticated) {
                // Navigate to login screen
                Navigator.pushReplacementNamed(context, '/login');
              } else {
                // TODO: Navigate to subscription screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Функция подписки скоро будет доступна!'),
                    backgroundColor: AppTheme.primaryColor,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade600,
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}

// Компонент кнопки воспроизведения аудио
class _AudioPlayButton extends StatefulWidget {
  final AudioVariant variant;
  final bool isLocked;

  const _AudioPlayButton({
    required this.variant,
    required this.isLocked,
  });

  @override
  State<_AudioPlayButton> createState() => _AudioPlayButtonState();
}

class _AudioPlayButtonState extends State<_AudioPlayButton> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Слушаем завершение трека один раз
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      setState(() {
        _isPlaying = false;
      });
    } else {
      setState(() {
        _isLoading = true;
      });

      try {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource(widget.variant.audioPath.replaceFirst('assets/', '')));

        setState(() {
          _isPlaying = true;
          _isLoading = false;
        });

        // Автоматически останавливаем через 10 секунд для превью
        if (widget.isLocked) {
          Future.delayed(const Duration(seconds: 10), () async {
            if (mounted && _isPlaying) {
              await _audioPlayer.stop();
              if (mounted) {
                setState(() {
                  _isPlaying = false;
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleAudio,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: widget.isLocked
              ? Colors.amber.shade600.withOpacity(0.2)
              : AppTheme.primaryColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: _isLoading
            ? const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  ),
                ),
              )
            : Icon(
                _isPlaying ? Icons.stop : Icons.play_arrow,
                color: widget.isLocked ? Colors.amber.shade600 : AppTheme.primaryColor,
                size: 28,
              ),
      ),
    );
  }
}
