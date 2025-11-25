package com.alarm.alarm_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.alarm.alarm_app/native_alarm"
    private val ALARM_CHANNEL = "com.alarm.alarm_app/alarm"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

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

        // Канал для управления звуком будильника
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "stopAlarm" -> {
                    android.util.Log.d("MainActivity", "🔕 Stopping alarm from Flutter...")
                    AlarmActivity.stopAlarmSound()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Проверяем, был ли запуск от будильника
        if (intent.action == "ALARM_RINGING") {
            val alarmId = intent.getIntExtra(AlarmActivity.EXTRA_ALARM_ID, 0)
            android.util.Log.d("MainActivity", "🔔 MainActivity opened by alarm, ID=$alarmId")
            // Маршрут будет обработан через getInitialRoute
        }
    }

    override fun getInitialRoute(): String? {
        // Если MainActivity открыта от AlarmActivity, открываем экран будильника
        if (intent.action == "ALARM_RINGING") {
            val alarmId = intent.getIntExtra(AlarmActivity.EXTRA_ALARM_ID, 0)
            android.util.Log.d("MainActivity", "🚀 getInitialRoute: /alarm_ringing/$alarmId")
            return "/alarm_ringing/$alarmId"
        }
        return super.getInitialRoute()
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
