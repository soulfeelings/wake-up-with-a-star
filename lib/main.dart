import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/alarm_ringing_screen.dart';
import 'config/supabase_config.dart';
import 'services/simple_auth_service.dart';
import 'services/alarm_scheduler_service.dart';
import 'providers/settings_provider.dart';
import 'providers/alarm_provider.dart';

// Глобальный ключ для навигации из фоновых процессов
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация Supabase
  await SupabaseConfig.initialize();

  // Инициализация сервисов
  final alarmScheduler = AlarmSchedulerService();
  await alarmScheduler.initialize();
  await alarmScheduler.requestPermissions();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.backgroundColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Wake up with a star',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      // КРИТИЧНО: Обработчик маршрутов для AlarmActivity
      onGenerateRoute: (settings) {
        print('🛣️ onGenerateRoute: ${settings.name}');

        // Проверяем маршрут вида /alarm_ringing/123
        if (settings.name != null && settings.name!.startsWith('/alarm_ringing/')) {
          final alarmIdStr = settings.name!.split('/').last;
          final alarmId = int.tryParse(alarmIdStr);

          if (alarmId != null) {
            print('✅ Opening AlarmRingingScreen for alarm ID: $alarmId');

            // Получаем будильник из провайдера
            final alarmsAsync = ref.read(alarmsProvider);

            return MaterialPageRoute(
              builder: (context) {
                return alarmsAsync.when(
                  data: (alarms) {
                    final alarm = alarms.where((a) => a.id.hashCode == alarmId).firstOrNull;
                    if (alarm != null) {
                      return AlarmRingingScreen(alarm: alarm);
                    }
                    // Fallback если не нашли будильник
                    return const HomeScreen();
                  },
                  loading: () => const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => const HomeScreen(),
                );
              },
              fullscreenDialog: true,
            );
          }
        }

        // Дефолтный маршрут
        return null;
      },
      home: const AuthWrapper(),
    );
  }
}

/// Обертка для проверки авторизации
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Даём время на инициализацию Supabase
    await Future.delayed(const Duration(milliseconds: 200));

    final authService = SimpleAuthService();
    final isAuth = await authService.isAuthenticated();

    if (mounted) {
      setState(() {
        _isAuthenticated = isAuth;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.accentColor,
          ),
        ),
      );
    }

    // Всегда показываем HomeScreen
    // Пользователь сам может перейти к входу через настройки/профиль
    return const HomeScreen();
  }
}
