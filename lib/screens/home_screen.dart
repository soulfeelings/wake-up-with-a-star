import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/alarm.dart';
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
  List<Alarm> alarms = [
    Alarm(
      id: '1',
      time: DateTime(2024, 1, 1, 7, 30),
      label: 'Утренняя пробежка',
      isEnabled: true,
      repeatDays: [0, 1, 2, 3, 4],
      voiceId: 'arnold',
    ),
    Alarm(
      id: '2',
      time: DateTime(2024, 1, 1, 12, 0),
      label: 'Обед',
      isEnabled: false,
      repeatDays: [0, 1, 2, 3, 4, 5, 6],
      voiceId: 'morgan_freeman',
    ),
    Alarm(
      id: '3',
      time: DateTime(2024, 1, 1, 22, 0),
      label: 'Время спать',
      isEnabled: true,
      repeatDays: [],
      voiceId: 'david_attenborough',
    ),
  ];

  void _toggleAlarm(String id, bool value) {
    setState(() {
      final index = alarms.indexWhere((a) => a.id == id);
      if (index != -1) {
        alarms[index] = alarms[index].copyWith(isEnabled: value);
      }
    });
  }

  void _editAlarm(Alarm alarm) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAlarmScreen(alarm: alarm),
      ),
    ).then((updatedAlarm) {
      if (updatedAlarm != null && updatedAlarm is Alarm) {
        setState(() {
          final index = alarms.indexWhere((a) => a.id == updatedAlarm.id);
          if (index != -1) {
            alarms[index] = updatedAlarm;
          }
        });
      }
    });
  }

  void _addAlarm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAlarmScreen(),
      ),
    ).then((newAlarm) {
      if (newAlarm != null && newAlarm is Alarm) {
        setState(() {
          alarms.add(newAlarm);
        });
      }
    });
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
                  'Celebrity Alarm',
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
            sliver: alarms.isEmpty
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
