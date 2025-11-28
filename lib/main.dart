import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/alarm_ringing_screen.dart';
import 'config/supabase_config.dart';
import 'services/simple_auth_service.dart';
import 'services/alarm_scheduler_service.dart';
import 'services/native_alarm_service.dart';
import 'providers/settings_provider.dart';
import 'providers/alarm_provider.dart';

// Глобальный ключ для навигации из фоновых процессов
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// ProviderContainer для доступа к данным вне widget tree
late ProviderContainer providerContainer;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀🚀🚀 APP STARTING');

  // Инициализация Supabase
  await SupabaseConfig.initialize();

  // Инициализация сервисов
  final alarmScheduler = AlarmSchedulerService();
  await alarmScheduler.initialize();
  await alarmScheduler.requestPermissions();

  // Инициализация NativeAlarmService
  await NativeAlarmService.initialize();
  NativeAlarmService.onShowAlarmScreen = (alarmId) {
    print('🔔🔔🔔 CALLBACK TRIGGERED! alarmId=$alarmId');
    _handleShowAlarmScreen(alarmId);
  };
  print('✅ NativeAlarmService callback set');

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

  providerContainer = ProviderContainer();
  runApp(const ProviderScope(child: MyApp()));
}

void _handleShowAlarmScreen(int alarmId) {
  print('🔔🔔🔔 _handleShowAlarmScreen called with alarmId=$alarmId');
  print('🔍 navigatorKey.currentState = ${navigatorKey.currentState}');
  print('🔍 navigatorKey.currentContext = ${navigatorKey.currentContext}');

  if (navigatorKey.currentState == null) {
    print('❌❌❌ navigatorKey.currentState is NULL! Navigator not ready yet!');
    return;
  }

  // Получаем будильники из провайдера
  final alarmsAsync = providerContainer.read(alarmsProvider);
  print('📋 alarmsAsync state: ${alarmsAsync.runtimeType}');

  alarmsAsync.when(
    data: (alarms) {
      print('📋 Got ${alarms.length} alarms');
      print('📋 Alarm IDs: ${alarms.map((a) => '${a.label}=${a.id.hashCode}').toList()}');

      final alarm = alarms.where((a) => a.id.hashCode == alarmId).firstOrNull;

      if (alarm != null) {
        print('✅✅✅ FOUND ALARM: ${alarm.label}');
        print('🚀🚀🚀 NAVIGATING TO AlarmRingingScreen...');

        // Навигация к экрану будильника
        try {
          navigatorKey.currentState!.push(
            MaterialPageRoute(
              builder: (context) {
                print('🏗️ Building AlarmRingingScreen for ${alarm.label}');
                return AlarmRingingScreen(alarm: alarm);
              },
              fullscreenDialog: true,
            ),
          );
          print('✅✅✅ Navigation push() completed successfully!');
        } catch (e) {
          print('❌❌❌ Error during navigation: $e');
        }
      } else {
        print('❌ Alarm not found for ID: $alarmId');
        print('Available alarm IDs: ${alarms.map((a) => '${a.label}=${a.id.hashCode}').toList()}');
      }
    },
    loading: () {
      print('⏳ Alarms still loading...');
    },
    error: (err, stack) {
      print('❌ Error loading alarms: $err');
      print('Stack: $stack');
    },
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Wake up with a star',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: _AlarmAwareHome(),
    );
  }
}

class _AlarmAwareHome extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AlarmAwareHome> createState() => _AlarmAwareHomeState();
}

class _AlarmAwareHomeState extends ConsumerState<_AlarmAwareHome> {
  bool _checkedForAlarm = false;

  @override
  void initState() {
    super.initState();
    print('🏠 _AlarmAwareHome initState');

    // Проверяем через небольшую задержку чтобы провайдеры успели инициализироваться
    Future.delayed(const Duration(milliseconds: 100), _checkForAlarmIntent);
  }

  Future<void> _checkForAlarmIntent() async {
    if (_checkedForAlarm) return;
    _checkedForAlarm = true;

    print('🔍 Checking for alarm intent...');
    // Callback уже настроен в main(), просто ждем
  }

  @override
  Widget build(BuildContext context) {
    print('🏠 _AlarmAwareHome build');
    return const AuthWrapper();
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
