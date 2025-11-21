import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../providers/alarm_provider.dart';
import '../widgets/celebrity_alarm_card.dart';
import '../widgets/staggered_animation.dart';
import '../widgets/skeleton_loader.dart';
import '../theme/app_theme.dart';
import 'alarm_creation_flow_screen.dart';
import 'add_alarm_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'alarm_ringing_screen.dart';
import 'voice_selection_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarmsAsync = ref.watch(alarmsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ).createShader(bounds),
                child: Text(
                  'Wake up with a star',
                  style: GoogleFonts.righteous(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.backgroundColor,
                      AppTheme.surfaceColor,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            sliver: alarmsAsync.when(
              data: (alarms) {
                // Если нет будильников - показываем каталог звезд
                if (alarms.isEmpty) {
                  return _buildCelebrityCatalog(context, ref);
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final alarm = alarms[index];
                      return StaggeredListAnimation(
                        index: index,
                        child: CelebrityAlarmCard(
                          alarm: alarm,
                          onTap: () => _editAlarm(context, ref, alarm),
                          onToggle: (value) => _toggleAlarm(ref, alarm.id, value),
                          onTest: () => _testAlarm(context, alarm),
                        ),
                      );
                    },
                    childCount: alarms.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: AlarmListSkeleton(itemCount: 5),
              ),
              error: (error, stack) => SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Ошибка загрузки будильников',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(alarmsProvider);
                        },
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: alarmsAsync.when(
        data: (alarms) {
          // Если есть будильники - показываем две кнопки
          if (alarms.isNotEmpty) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Кнопка каталога
                FloatingActionButton(
                  heroTag: 'catalog_fab',
                  onPressed: () => _showCatalog(context, ref),
                  child: const Icon(Icons.grid_view),
                ),
                const SizedBox(width: 16),
                // Кнопка добавления
                FloatingActionButton.extended(
                  heroTag: 'add_fab',
                  onPressed: () => _addAlarm(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Добавить будильник'),
                ),
              ],
            );
          }
          // Если нет будильников - только кнопка добавления
          return FloatingActionButton.extended(
            onPressed: () => _addAlarm(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Добавить будильник'),
          );
        },
        loading: () => FloatingActionButton.extended(
          onPressed: () => _addAlarm(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Добавить будильник'),
        ),
        error: (_, __) => FloatingActionButton.extended(
          onPressed: () => _addAlarm(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Добавить будильник'),
        ),
      ),
    );
  }

  void _editAlarm(BuildContext context, WidgetRef ref, Alarm alarm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAlarmScreen(alarm: alarm),
      ),
    ).then((_) {
      // Refresh alarms after editing
      ref.invalidate(alarmsProvider);
    });
  }

  void _addAlarm(BuildContext context, WidgetRef ref) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AlarmCreationFlowScreen(),
      ),
    ).then((_) {
      // Refresh alarms after adding
      ref.invalidate(alarmsProvider);
    });
  }

  Future<void> _toggleAlarm(WidgetRef ref, String alarmId, bool value) async {
    try {
      await ref.read(alarmsProvider.notifier).toggleAlarm(alarmId, value);
    } catch (e) {
      print('Error toggling alarm: $e');
    }
  }

  void _testAlarm(BuildContext context, Alarm alarm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AlarmRingingScreen(alarm: alarm),
      ),
    ).then((result) {
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result == 'dismiss'
                  ? 'Будильник выключен'
                  : 'Будильник отложен на 5 минут',
            ),
            backgroundColor: result == 'dismiss'
                ? AppTheme.successColor
                : AppTheme.warningColor,
          ),
        );
      }
    });
  }

  void _showCatalog(BuildContext context, WidgetRef ref) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VoiceSelectionScreen(
          selectedVoiceId: '',
        ),
      ),
    );
  }

  Widget _buildCelebrityCatalog(BuildContext context, WidgetRef ref) {
    final groupedVoices = <String, List<CelebrityVoice>>{};
    for (var voice in celebrityVoices) {
      groupedVoices.putIfAbsent(voice.category, () => []).add(voice);
    }

    final allItems = <Widget>[];
    var itemIndex = 0;

    for (var entry in groupedVoices.entries) {
      // Заголовок категории
      allItems.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            entry.key,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.secondaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      );

      // Карточки звезд
      for (var voice in entry.value) {
        allItems.add(
          StaggeredListAnimation(
            index: itemIndex++,
            child: _CelebrityCard(
              voice: voice,
              onTap: () => _selectCelebrity(context, ref, voice),
            ),
          ),
        );
      }
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => allItems[index],
        childCount: allItems.length,
      ),
    );
  }

  void _selectCelebrity(BuildContext context, WidgetRef ref, CelebrityVoice celebrity) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AlarmCreationFlowScreen(),
      ),
    ).then((_) {
      ref.invalidate(alarmsProvider);
    });
  }
}

class _CelebrityCard extends StatelessWidget {
  final CelebrityVoice voice;
  final VoidCallback onTap;

  const _CelebrityCard({
    required this.voice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Celebrity image
              _buildCelebrityImage(voice),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.85),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top badge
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
                        voice.category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Celebrity info
                    Text(
                      voice.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      voice.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // Wake up time
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.alarm,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Встаёт в ${voice.wakeUpTime}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
