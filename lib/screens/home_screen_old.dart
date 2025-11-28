import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/alarm.dart';
import '../services/simple_auth_service.dart';
import '../services/supabase_service.dart';
import '../widgets/alarm_card.dart';
import '../widgets/staggered_animation.dart';
import '../theme/app_theme.dart';
import 'add_alarm_screen.dart';
import 'profile_screen.dart';
import 'alarm_ringing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SimpleAuthService _authService = SimpleAuthService();
  final SupabaseService _supabaseService = SupabaseService();

  List<Alarm> alarms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    setState(() => _isLoading = true);

    final userId = await _authService.getCurrentUserId();
    if (userId != null) {
      final loadedAlarms = await _supabaseService.getAlarms(userId);
      if (mounted) {
        setState(() {
          alarms = loadedAlarms;
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleAlarm(String id, bool value) async {
    // Оптимистичное обновление UI
    setState(() {
      final index = alarms.indexWhere((a) => a.id == id);
      if (index != -1) {
        alarms[index] = alarms[index].copyWith(isEnabled: value);
      }
    });

    // Обновление в базе данных
    final success = await _supabaseService.toggleAlarm(id, value);

    if (!success) {
      // Откатить изменения если не удалось
      setState(() {
        final index = alarms.indexWhere((a) => a.id == id);
        if (index != -1) {
          alarms[index] = alarms[index].copyWith(isEnabled: !value);
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось обновить будильник'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _editAlarm(Alarm alarm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAlarmScreen(alarm: alarm),
      ),
    ).then((_) {
      _loadAlarms(); // Перезагрузить будильники после редактирования
    });
  }

  void _addAlarm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAlarmScreen(),
      ),
    ).then((_) {
      _loadAlarms(); // Перезагрузить будильники после добавления
    });
  }

  Future<void> _deleteAlarm(String id) async {
    final success = await _supabaseService.deleteAlarm(id);

    if (success) {
      _loadAlarms();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Не удалось удалить будильник'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _testAlarm(Alarm alarm) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  ).then((_) => _loadAlarms()); // Обновить при возвращении
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ).createShader(bounds),
                child: Text(
                  'Celebrity Alarm',
                  style: GoogleFonts.righteous(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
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
            sliver: _isLoading
                ? const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.accentColor,
                      ),
                    ),
                  )
                : alarms.isEmpty
                    ? SliverFillRemaining(
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 800),
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: value,
                                      child: Icon(
                                        Icons.alarm_add,
                                        size: 80,
                                        color: AppTheme.textSecondary.withOpacity(value),
                                      ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Нет будильников',
                                  style: Theme.of(context).textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Нажмите + чтобы добавить',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final alarm = alarms[index];
                        return StaggeredListAnimation(
                          index: index,
                          child: AlarmCard(
                            alarm: alarm,
                            onTap: () => _editAlarm(alarm),
                            onToggle: (value) => _toggleAlarm(alarm.id, value),
                            onTest: () => _testAlarm(alarm),
                          ),
                        );
                      },
                      childCount: alarms.length,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAlarm,
        icon: const Icon(Icons.add),
        label: const Text('Добавить будильник'),
      ),
    );
  }
}
