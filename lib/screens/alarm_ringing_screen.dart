import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';
import '../services/native_alarm_service.dart';

class AlarmRingingScreen extends StatefulWidget {
  final Alarm alarm;

  const AlarmRingingScreen({
    super.key,
    required this.alarm,
  });

  @override
  State<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends State<AlarmRingingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late AnimationController _shakeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    // Включаем полноэкранный режим
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _shakeAnimation = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );

    // НЕ запускаем локальный аудиоплеер - звук воспроизводится НАТИВНО через AlarmActivity
    // Он уже играет когда открывается этот экран
  }

  @override
  void dispose() {
    // Восстанавливаем системный UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    _pulseController.dispose();
    _waveController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _snoozeAlarm() async {
    print('🔕 Stopping alarm (snooze): ${widget.alarm.id}');

    try {
      // Останавливаем звук через нативный метод
      await NativeAlarmService.stopAlarmSound();
      print('✅ Alarm stopped successfully');
    } catch (e) {
      print('❌ Error stopping alarm: $e');
    }

    if (mounted) {
      Navigator.pop(context, 'snooze');
    }
  }

  void _dismissAlarm() async {
    print('🔕 Stopping alarm (dismiss): ${widget.alarm.id}');

    try {
      // Останавливаем звук через нативный метод
      await NativeAlarmService.stopAlarmSound();
      print('✅ Alarm stopped successfully');
    } catch (e) {
      print('❌ Error stopping alarm: $e');
    }

    if (mounted) {
      Navigator.pop(context, 'dismiss');
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = celebrityVoices.firstWhere(
      (v) => v.id == widget.alarm.voiceId,
      orElse: () => celebrityVoices.first,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor.withOpacity(0.8),
              AppTheme.backgroundColor,
              AppTheme.surfaceColor,
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 20,
            bottom: MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Время
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_shakeAnimation.value, 0),
                    child: Text(
                      widget.alarm.formattedTime,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                            shadows: [
                              Shadow(
                                color: AppTheme.primaryColor.withOpacity(0.5),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              // Название будильника
              if (widget.alarm.label.isNotEmpty)
                Text(
                  widget.alarm.label,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 60),
              // Анимированный аватар знаменитости
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Волны
                      ...List.generate(3, (index) {
                        return AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            final delay = index * 0.3;
                            final scale = 1.0 +
                                ((_waveController.value + delay) % 1.0) * 2.0;
                            final opacity =
                                1.0 - ((_waveController.value + delay) % 1.0);
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 200,
                                height: 200,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppTheme.primaryColor
                                        .withOpacity(opacity * 0.3),
                                    width: 3,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                      // Пульсирующий аватар
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor
                                        .withOpacity(0.5),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: CelebrityAvatar(
                                imageUrl: voice.imageUrl,
                                name: voice.name,
                                size: 200,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Имя знаменитости
              Text(
                voice.name,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'будит вас!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.secondaryColor,
                    ),
              ),
              const SizedBox(height: 60),
              // Кнопки управления
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Кнопка Snooze
                    _AlarmButton(
                      icon: Icons.snooze,
                      label: 'Отложить',
                      color: AppTheme.warningColor,
                      onPressed: _snoozeAlarm,
                    ),
                    // Кнопка Dismiss
                    _AlarmButton(
                      icon: Icons.alarm_off,
                      label: 'Выключить',
                      color: AppTheme.successColor,
                      onPressed: _dismissAlarm,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlarmButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _AlarmButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_AlarmButton> createState() => _AlarmButtonState();
}

class _AlarmButtonState extends State<_AlarmButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onPressed();
        },
        onTapCancel: () => _controller.reverse(),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: widget.color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
