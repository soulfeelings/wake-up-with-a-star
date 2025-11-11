import 'package:flutter/material.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';

class AlarmCard extends StatelessWidget {
  final Alarm alarm;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final voice = celebrityVoices.firstWhere(
      (v) => v.id == alarm.voiceId,
      orElse: () => celebrityVoices.first,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alarm.formattedTime,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: alarm.isEnabled
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (alarm.label.isNotEmpty)
                      Text(
                        alarm.label,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: alarm.isEnabled
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                            ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          voice.imageUrl,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          voice.name,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: alarm.isEnabled
                                    ? AppTheme.secondaryColor
                                    : AppTheme.textSecondary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alarm.repeatDaysString,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Switch(
                value: alarm.isEnabled,
                onChanged: onToggle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
