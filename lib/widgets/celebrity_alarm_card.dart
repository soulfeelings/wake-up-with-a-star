import 'package:flutter/material.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';

class CelebrityAlarmCard extends StatefulWidget {
  final Alarm alarm;
  final VoidCallback onTap;
  final Future<void> Function(bool) onToggle;
  final VoidCallback? onTest;

  const CelebrityAlarmCard({
    super.key,
    required this.alarm,
    required this.onTap,
    required this.onToggle,
    this.onTest,
  });

  @override
  State<CelebrityAlarmCard> createState() => _CelebrityAlarmCardState();
}

class _CelebrityAlarmCardState extends State<CelebrityAlarmCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  Future<void> _handleToggle(bool value) async {
    if (_isLoading) return; // Игнорируем если уже в процессе

    setState(() => _isLoading = true);

    try {
      await widget.onToggle(value);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final celebrity = getCelebrityById(widget.alarm.voiceId) ?? celebrityVoices.first;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: GestureDetector(
          onTap: _isLoading ? null : widget.onTap,
          onTapDown: _isLoading ? null : (_) => _scaleController.forward(),
          onTapUp: _isLoading ? null : (_) => _scaleController.reverse(),
          onTapCancel: _isLoading ? null : () => _scaleController.reverse(),
          child: Stack(
            children: [
              // Main card with celebrity image
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Celebrity image
                      _buildCelebrityImage(celebrity),

                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.3),
                              Colors.black.withOpacity(0.8),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),

                      // Disabled overlay
                      if (!widget.alarm.isEnabled)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ),

                      // Content
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row with toggle and test
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Category badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    celebrity.category,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    if (widget.onTest != null)
                                      IconButton(
                                        onPressed: widget.onTest,
                                        icon: const Icon(
                                          Icons.play_circle_outline,
                                          color: Colors.white,
                                        ),
                                        tooltip: 'Тест',
                                      ),
                                    _isLoading
                                        ? const SizedBox(
                                            width: 48,
                                            height: 32,
                                            child: Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                        : Transform.scale(
                                            scale: 1.2,
                                            child: Switch(
                                              value: widget.alarm.isEnabled,
                                              onChanged: (value) => _handleToggle(value),
                                              activeColor: AppTheme.successColor,
                                            ),
                                          ),
                                  ],
                                ),
                              ],
                            ),

                            const Spacer(),

                            // Bottom content
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Alarm label (название будильника)
                                      if (widget.alarm.label.isNotEmpty)
                                        Container(
                                          margin: const EdgeInsets.only(bottom: 6),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryColor.withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            widget.alarm.label,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      // Celebrity name
                                      Text(
                                        celebrity.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        softWrap: false,
                                      ),
                                      const SizedBox(height: 8),
                                      // Repeat days
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.repeat,
                                            size: 14,
                                            color: Colors.white.withOpacity(0.7),
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              widget.alarm.repeatDaysString,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.7),
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // Wake up time - BIG
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Встаёт в',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      celebrity.wakeUpTime,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Loading overlay
              if (_isLoading)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCelebrityImage(CelebrityVoice celebrity) {
    if (celebrity.imageUrl.startsWith('http')) {
      return Image.network(
        celebrity.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(celebrity),
      );
    } else if (celebrity.imageUrl.startsWith('assets/') ||
               celebrity.imageUrl.contains('alarm_app/assets/')) {
      final assetPath = celebrity.imageUrl.replaceFirst('alarm_app/', '');
      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(celebrity),
      );
    } else {
      return _buildPlaceholder(celebrity);
    }
  }

  Widget _buildPlaceholder(CelebrityVoice celebrity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor.withOpacity(0.8),
            AppTheme.secondaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Center(
        child: Text(
          celebrity.name.split(' ').map((n) => n[0]).take(2).join(),
          style: const TextStyle(
            fontSize: 60,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
