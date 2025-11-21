import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';

class AudioTrackSelectionScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Аудио: ${celebrity.name}'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: celebrity.audioVariants.length,
        itemBuilder: (context, index) {
          final variant = celebrity.audioVariants[index];
          final isSelected = variant.id == selectedAudioVariantId;
          final isLocked = variant.isPremium && !hasPremium;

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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLocked
              ? () => _showPremiumDialog(context)
              : () => Navigator.pop(context, variant.id),
          borderRadius: BorderRadius.circular(16),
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
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                // Play icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isLocked
                        ? AppTheme.textSecondary.withOpacity(0.3)
                        : AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isLocked ? Icons.lock : Icons.play_arrow,
                    color: isLocked
                        ? AppTheme.textSecondary
                        : AppTheme.primaryColor,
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
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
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
                            ? 'Доступно с подпиской'
                            : 'Нажмите для выбора',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Selected indicator
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.successColor,
                    size: 28,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPremiumDialog(BuildContext context) {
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
              Icons.star,
              color: Colors.amber.shade600,
            ),
            const SizedBox(width: 8),
            const Text('Premium контент'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: 64,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Этот трек доступен только для подписчиков Premium.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Оформите подписку, чтобы получить доступ ко всем аудиодорожкам.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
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
              // TODO: Navigate to subscription screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade600,
            ),
            child: const Text('Подписаться'),
          ),
        ],
      ),
    );
  }
}
