import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/celebrity_voice.dart';
import '../models/subscription.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';
import '../widgets/staggered_animation.dart';
import 'subscription_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final UserProfile profile = mockUserProfile;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar с профилем
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.secondaryColor,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Аватар
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Container(
                                  color: AppTheme.cardColor,
                                  child: Icon(
                                    Icons.person,
                                    size: 50,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      // Имя
                      Text(
                        profile.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Участник с ${profile.joinDate.day}.${profile.joinDate.month}.${profile.joinDate.year}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                      ),
                      const SizedBox(height: 16),
                      // Подписка
                      if (profile.currentSubscriptionId != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Premium подписчик',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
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
          ),
          // Статистика
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: StaggeredListAnimation(
                index: 0,
                child: _StatisticsSection(profile: profile),
              ),
            ),
          ),
          // Табы
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.textSecondary,
                indicatorColor: AppTheme.primaryColor,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Достижения'),
                  Tab(text: 'Звезды'),
                  Tab(text: 'История'),
                ],
              ),
            ),
          ),
          // Контент табов
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AchievementsTab(profile: profile),
                _CelebritiesTab(profile: profile),
                _HistoryTab(profile: profile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatisticsSection extends StatelessWidget {
  final UserProfile profile;

  const _StatisticsSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Статистика',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.alarm_on,
                  value: '${profile.totalWakeUps}',
                  label: 'Подъемов',
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle,
                  value: '${profile.successRate.toStringAsFixed(0)}%',
                  label: 'Успешность',
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department,
                  value: '${profile.currentStreak}',
                  label: 'Текущая серия',
                  color: AppTheme.accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.emoji_events,
                  value: '${profile.unlockedAchievementsCount}',
                  label: 'Достижений',
                  color: AppTheme.warningColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AchievementsTab extends StatelessWidget {
  final UserProfile profile;

  const _AchievementsTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    final unlockedAchievements =
        profile.achievements.where((a) => a.isUnlocked).toList();
    final lockedAchievements =
        profile.achievements.where((a) => !a.isUnlocked).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (unlockedAchievements.isNotEmpty) ...[
          Text(
            'Разблокировано (${unlockedAchievements.length})',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ...unlockedAchievements.asMap().entries.map((entry) {
            return StaggeredListAnimation(
              index: entry.key,
              child: _AchievementCard(
                achievement: entry.value,
                isUnlocked: true,
              ),
            );
          }),
          const SizedBox(height: 32),
        ],
        if (lockedAchievements.isNotEmpty) ...[
          Text(
            'Заблокировано (${lockedAchievements.length})',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: 16),
          ...lockedAchievements.asMap().entries.map((entry) {
            return StaggeredListAnimation(
              index: unlockedAchievements.length + entry.key,
              child: _AchievementCard(
                achievement: entry.value,
                isUnlocked: false,
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;

  const _AchievementCard({
    required this.achievement,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppTheme.cardColor
            : AppTheme.surfaceColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: isUnlocked
            ? Border.all(
                color: AppTheme.primaryColor.withOpacity(0.3),
                width: 1,
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppTheme.primaryColor.withOpacity(0.2)
                  : AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: TextStyle(
                  fontSize: 32,
                  color: isUnlocked ? null : Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                if (isUnlocked && achievement.unlockedDate != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Получено ${achievement.unlockedDate!.day}.${achievement.unlockedDate!.month}.${achievement.unlockedDate!.year}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ],
            ),
          ),
          if (isUnlocked)
            const Icon(
              Icons.check_circle,
              color: AppTheme.successColor,
              size: 28,
            ),
        ],
      ),
    );
  }
}

class _CelebritiesTab extends StatelessWidget {
  final UserProfile profile;

  const _CelebritiesTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    final unlockedCelebs = celebrityVoices
        .where((c) => profile.unlockedCelebrities.contains(c.id))
        .toList();
    final lockedCelebs = celebrityVoices
        .where((c) => !profile.unlockedCelebrities.contains(c.id))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Мои звезды (${unlockedCelebs.length}/${celebrityVoices.length})',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        ...unlockedCelebs.asMap().entries.map((entry) {
          return StaggeredListAnimation(
            index: entry.key,
            child: _CelebrityCard(
              celebrity: entry.value,
              isUnlocked: true,
            ),
          );
        }),
        if (lockedCelebs.isNotEmpty) ...[
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Доступно с Premium',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textSecondary,
                      ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SubscriptionScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.star, size: 18),
                label: const Text('Подписаться'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...lockedCelebs.asMap().entries.map((entry) {
            return StaggeredListAnimation(
              index: unlockedCelebs.length + entry.key,
              child: _CelebrityCard(
                celebrity: entry.value,
                isUnlocked: false,
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _CelebrityCard extends StatelessWidget {
  final CelebrityVoice celebrity;
  final bool isUnlocked;

  const _CelebrityCard({
    required this.celebrity,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked
            ? AppTheme.cardColor
            : AppTheme.surfaceColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CelebrityAvatar(
                imageUrl: celebrity.imageUrl,
                name: celebrity.name,
                size: 60,
              ),
              if (!isUnlocked)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  celebrity.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  celebrity.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            const Icon(
              Icons.check_circle,
              color: AppTheme.successColor,
              size: 24,
            ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final UserProfile profile;

  const _HistoryTab({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile.wakeUpHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'История подъемов пока пуста',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: profile.wakeUpHistory.length,
      itemBuilder: (context, index) {
        final record = profile.wakeUpHistory[index];
        final celebrity = celebrityVoices.firstWhere(
          (c) => c.id == record.celebrityId,
          orElse: () => celebrityVoices.first,
        );

        return StaggeredListAnimation(
          index: index,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: record.onTime
                    ? AppTheme.successColor.withOpacity(0.3)
                    : AppTheme.warningColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                CelebrityAvatar(
                  imageUrl: celebrity.imageUrl,
                  name: celebrity.name,
                  size: 50,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record.date.day}.${record.date.month}.${record.date.year}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        celebrity.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.secondaryColor,
                            ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Icon(
                      record.onTime ? Icons.check_circle : Icons.access_time,
                      color: record.onTime
                          ? AppTheme.successColor
                          : AppTheme.warningColor,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record.onTime ? 'Вовремя' : '+${record.delayMinutes} мин',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: record.onTime
                                ? AppTheme.successColor
                                : AppTheme.warningColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppTheme.backgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
