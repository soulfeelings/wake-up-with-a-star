import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_provider.dart';
import '../providers/alarm_provider.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/statistics_chart.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_utils.dart';
import '../models/user_profile.dart';
import '../services/simple_auth_service.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
      ),
      body: profileAsync.when(
        data: (profile) {
          // If no profile (user not authenticated), show login screen
          if (profile == null) {
            return LoginScreen(
              onLoginSuccess: () {
                // Refresh providers after login
                ref.invalidate(currentUserIdProvider);
                ref.invalidate(userProfileProvider);
              },
            );
          }

          return ResponsiveConstrainedBox(
            child: SingleChildScrollView(
              padding: ResponsiveUtils.getResponsivePadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header with avatar and basic info
                  _buildHeader(context, profile),
                  const SizedBox(height: 32),

                  // Stats Cards
                  _buildStatsCards(context, profile),
                  const SizedBox(height: 24),

                  // Success Rate Chart
                  _buildSuccessRateSection(context, profile),
                  const SizedBox(height: 24),

                  // Wake Up Time Chart
                  _buildWakeUpTimeChartSection(context, profile),
                  const SizedBox(height: 24),

                  // Weekly Heatmap
                  if (profile.wakeUpHistory.isNotEmpty)
                    Card(
                      child: WeeklyHeatmap(records: profile.wakeUpHistory),
                    ),
                  const SizedBox(height: 24),

                  // Achievements Section
                  _buildAchievementsSection(context, profile),
                  const SizedBox(height: 24),

                  // Recent Wake Ups
                  _buildRecentWakeUps(context, profile),
                  const SizedBox(height: 24),

                  // Logout Button
                  _buildLogoutButton(context, ref),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: ProfileStatsSkeleton()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text(
                'Ошибка загрузки профиля',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProfile profile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.primaryColor,
              child: Text(
                profile.name[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              profile.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Присоединился ${_formatDate(profile.joinDate)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, UserProfile profile) {
    final stats = [
      {
        'icon': Icons.alarm,
        'value': profile.totalWakeUps.toString(),
        'label': 'Всего подъемов',
        'color': AppTheme.primaryColor,
      },
      {
        'icon': Icons.check_circle,
        'value': profile.successfulWakeUps.toString(),
        'label': 'Успешных',
        'color': AppTheme.successColor,
      },
      {
        'icon': Icons.local_fire_department,
        'value': profile.currentStreak.toString(),
        'label': 'Текущая серия',
        'color': AppTheme.warningColor,
      },
      {
        'icon': Icons.emoji_events,
        'value': profile.longestStreak.toString(),
        'label': 'Лучшая серия',
        'color': AppTheme.secondaryColor,
      },
    ];

    return Row(
      children: stats.map((stat) {
        return Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    stat['icon'] as IconData,
                    size: 24,
                    color: stat['color'] as Color,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stat['value'] as String,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stat['label'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSuccessRateSection(BuildContext context, UserProfile profile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Процент успеха',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SuccessRateChart(successRate: profile.successRate),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '${profile.successRate.toStringAsFixed(1)}% успешных подъемов',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWakeUpTimeChartSection(BuildContext context, UserProfile profile) {
    if (profile.wakeUpHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'История пробуждений',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Зеленые точки = вовремя, красные = с опозданием',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            WakeUpTimeChart(records: profile.wakeUpHistory),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsSection(BuildContext context, UserProfile profile) {
    final unlockedAchievements = profile.achievements.where((achievement) => achievement.isUnlocked).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Достижения',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${unlockedAchievements.length}/${profile.achievements.length}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primaryColor,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: profile.achievements.length,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemBuilder: (context, index) {
              final achievement = profile.achievements[index];
              return _buildAchievementCard(context, achievement);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(BuildContext context, Achievement achievement) {
    return Card(
      margin: const EdgeInsets.only(right: 12),
      color: achievement.isUnlocked ? AppTheme.cardColor : AppTheme.surfaceColor,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              achievement.icon,
              style: TextStyle(
                fontSize: 32,
                color: achievement.isUnlocked ? null : Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.name,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentWakeUps(BuildContext context, UserProfile profile) {
    if (profile.wakeUpHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    final recentWakeUps = profile.wakeUpHistory.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Последние пробуждения',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 12),
        ...recentWakeUps.map((record) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  record.onTime ? Icons.check_circle : Icons.snooze,
                  color: record.onTime ? AppTheme.successColor : AppTheme.warningColor,
                ),
                title: Text(_formatDate(record.date)),
                subtitle: Text(
                  record.onTime
                      ? 'Вовремя'
                      : 'Опоздание: ${record.delayMinutes} мин',
                ),
                trailing: Text(
                  '${record.wakeUpTime.hour.toString().padLeft(2, '0')}:${record.wakeUpTime.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            )),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'янв', 'фев', 'мар', 'апр', 'май', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Card(
      child: InkWell(
        onTap: () => _showLogoutDialog(context, ref),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.logout,
                  color: AppTheme.errorColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Выйти из аккаунта',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Вы сможете войти снова в любое время',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Выйти из аккаунта?'),
          content: const Text('Вы уверены, что хотите выйти? Все ваши данные сохранятся.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () async {
                // Perform logout
                final authService = SimpleAuthService();
                await authService.signOut();

                // Close dialog
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }

                // Navigate back to home first
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);

                  // Now invalidate providers to reload data
                  ref.invalidate(currentUserIdProvider);
                  ref.invalidate(userProfileProvider);

                  // Show success message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Вы успешно вышли из аккаунта'),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
              child: const Text(
                'Выйти',
                style: TextStyle(color: AppTheme.errorColor),
              ),
            ),
          ],
        );
      },
    );
  }
}
