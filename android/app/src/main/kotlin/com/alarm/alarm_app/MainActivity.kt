package com.alarm.alarm_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.alarm.alarm_app/native_alarm"
    private val ALARM_CHANNEL = "com.alarm.alarm_app/alarm"

    private var alarmChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        android.util.Log.d("MainActivity", "📱 onCreate called, action=${intent?.action}")

        setupAlarmFlags()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        android.util.Log.d("MainActivity", "📱 onNewIntent called, action=${intent.action}")

        // Обновляем intent
        setIntent(intent)

        setupAlarmFlags()

        // Если приложение уже запущено и пришел будильник - отправляем событие в Flutter
        if (intent.action == "ALARM_RINGING") {
            val alarmId = intent.getIntExtra(AlarmActivity.EXTRA_ALARM_ID, 0)
            android.util.Log.d("MainActivity", "🔔 Sending alarm event to Flutter: $alarmId")

            alarmChannel?.invokeMethod("showAlarmScreen", alarmId)
        }
    }

    private fun setupAlarmFlags() {
        // Больше не требуется - уведомление само показывается поверх экрана
        // Оставляем метод для совместимости
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Кэшируем engine для доступа из BroadcastReceiver
        io.flutter.embedding.engine.FlutterEngineCache
            .getInstance()
            .put("main_engine", flutterEngine)

        // Канал для планирования будильников
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val alarmId = call.argument<Int>("alarmId") ?: 0
                    val timestamp = call.argument<Long>("timestamp") ?: 0L
                    val audioPath = call.argument<String>("audioPath") ?: ""
                    val volume = call.argument<Double>("volume")?.toFloat() ?: 1.0f
                    val vibrate = call.argument<Boolean>("vibrate") ?: true

                    scheduleAlarm(alarmId, timestamp, audioPath, volume, vibrate)
                    result.success(null)
                }
                "cancelAlarm" -> {
                    val alarmId = call.argument<Int>("alarmId") ?: 0
                    cancelAlarm(alarmId)
                    result.success(null)
                }
                "cancelAllAlarms" -> {
                    // Отменяем все возможные ID (базовый + 7 повторяющихся)
                    val baseId = call.argument<Int>("baseId") ?: 0
                    cancelAlarm(baseId)
                    for (i in 0..6) {
                        cancelAlarm(baseId + i + 1000)
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Канал для управления звуком будильника и событий
        alarmChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL)
        alarmChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "stopAlarm" -> {
                    android.util.Log.d("MainActivity", "🔕 Stopping alarm from Flutter...")
                    // Убираем уведомление
                    val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager
                    notificationManager.cancel(AlarmReceiver.NOTIFICATION_ID)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Если это первый запуск от будильника, отправляем событие
        if (intent?.action == "ALARM_RINGING") {
            val alarmId = intent.getIntExtra(AlarmActivity.EXTRA_ALARM_ID, 0)
            android.util.Log.d("MainActivity", "🔔🔔🔔 Initial alarm, will send to Flutter: $alarmId")
            // Отправляем через несколько попыток с увеличивающейся задержкой
            val delays = listOf(500L, 1000L, 2000L, 3000L)
            delays.forEach { delay ->
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                    android.util.Log.d("MainActivity", "⏰⏰⏰ Attempt at ${delay}ms - invoking showAlarmScreen: $alarmId")
                    try {
                        alarmChannel?.invokeMethod("showAlarmScreen", alarmId)
                        android.util.Log.d("MainActivity", "✅ invokeMethod called successfully at ${delay}ms")
                    } catch (e: Exception) {
                        android.util.Log.e("MainActivity", "❌ Error invoking method at ${delay}ms: $e")
                    }
                }, delay)
            }
        }
    }

    override fun getInitialRoute(): String? {
        // Если MainActivity открыта от AlarmActivity, открываем экран будильника
        if (intent?.action == "ALARM_RINGING") {
            val alarmId = intent.getIntExtra(AlarmActivity.EXTRA_ALARM_ID, 0)
            android.util.Log.d("MainActivity", "🚀🚀🚀 getInitialRoute returning: /alarm_ringing/$alarmId")
            val route = "/alarm_ringing/$alarmId"
            android.util.Log.d("MainActivity", "Route type: ${route::class.java}")
            return route
        }
        android.util.Log.d("MainActivity", "🚀 getInitialRoute returning default (null)")
        return null
    }

    private fun scheduleAlarm(alarmId: Int, timestamp: Long, audioPath: String, volume: Float, vibrate: Boolean) {
        android.util.Log.d("MainActivity", "📅 scheduleAlarm called: ID=$alarmId, audioPath=$audioPath, volume=$volume, vibrate=$vibrate")
        android.util.Log.d("MainActivity", "📅 Timestamp: $timestamp (${java.util.Date(timestamp)})")

        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager

        val intent = Intent(this, AlarmReceiver::class.java).apply {
            putExtra("alarmId", alarmId)
            putExtra("audioPath", audioPath)
            putExtra("volume", volume)
            putExtra("vibrate", vibrate)
        }

        android.util.Log.d("MainActivity", "✅ Intent extras set successfully")

        val pendingIntent = PendingIntent.getBroadcast(
            this,
            alarmId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Используем setAlarmClock для максимального приоритета
        val alarmClockInfo = AlarmManager.AlarmClockInfo(timestamp, pendingIntent)
        alarmManager.setAlarmClock(alarmClockInfo, pendingIntent)
    }

    private fun cancelAlarm(alarmId: Int) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            alarmId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)
        pendingIntent.cancel()
    }
}
