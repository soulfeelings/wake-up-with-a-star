package com.alarm.alarm_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

class AlarmReceiver : BroadcastReceiver() {
    companion object {
        const val CHANNEL_ID = "alarm_channel"
        const val NOTIFICATION_ID = 1001
        const val ACTION_DISMISS = "com.alarm.alarm_app.ACTION_DISMISS"
        const val ACTION_SNOOZE = "com.alarm.alarm_app.ACTION_SNOOZE"
    }

    override fun onReceive(context: Context, intent: Intent) {
        android.util.Log.d("AlarmReceiver", "🔔 Alarm received! Action: ${intent.action}")

        when (intent.action) {
            ACTION_DISMISS -> {
                android.util.Log.d("AlarmReceiver", "✖️ Dismiss action")
                handleDismiss(context, intent)
            }
            ACTION_SNOOZE -> {
                android.util.Log.d("AlarmReceiver", "💤 Snooze action")
                handleSnooze(context, intent)
            }
            else -> {
                // Обычное срабатывание будильника
                handleAlarm(context, intent)
            }
        }
    }

    private fun handleAlarm(context: Context, intent: Intent) {
        val audioPath = intent.getStringExtra("audioPath")
        val volume = intent.getFloatExtra("volume", 1.0f)
        val vibrate = intent.getBooleanExtra("vibrate", true)
        val alarmId = intent.getIntExtra("alarmId", 0)

        android.util.Log.d("AlarmReceiver", "📋 Alarm data: alarmId=$alarmId, audioPath=$audioPath")

        if (audioPath == null) {
            android.util.Log.e("AlarmReceiver", "❌ audioPath is NULL!")
            return
        }

        // Показываем уведомление
        showAlarmNotification(context, alarmId, audioPath, volume, vibrate)
    }

    private fun showAlarmNotification(context: Context, alarmId: Int, audioPath: String, volume: Float, vibrate: Boolean) {
        android.util.Log.d("AlarmReceiver", "📢 Creating notification for alarm $alarmId")
        createNotificationChannel(context)

        // Intent для открытия приложения при клике на уведомление
        val openAppIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            action = "ALARM_RINGING"
            putExtra("alarmId", alarmId)
        }
        val openAppPendingIntent = PendingIntent.getActivity(
            context, alarmId, openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Intent для кнопки "Отключить"
        val dismissIntent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_DISMISS
            putExtra("alarmId", alarmId)
        }
        val dismissPendingIntent = PendingIntent.getBroadcast(
            context, alarmId + 10000, dismissIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Intent для кнопки "Отложить"
        val snoozeIntent = Intent(context, AlarmReceiver::class.java).apply {
            action = ACTION_SNOOZE
            putExtra("alarmId", alarmId)
            putExtra("audioPath", audioPath)
            putExtra("volume", volume)
            putExtra("vibrate", vibrate)
        }
        val snoozePendingIntent = PendingIntent.getBroadcast(
            context, alarmId + 20000, snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        android.util.Log.d("AlarmReceiver", "📢 Building notification...")
        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle("⏰ Будильник!")
            .setContentText("Пора просыпаться!")
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setAutoCancel(false)
            .setOngoing(true)
            .setContentIntent(openAppPendingIntent)
            .addAction(android.R.drawable.ic_delete, "Отключить", dismissPendingIntent)
            .addAction(android.R.drawable.ic_menu_recent_history, "Отложить", snoozePendingIntent)
            .setFullScreenIntent(openAppPendingIntent, true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setSound(null) // Убираем звук из уведомления
            .setVibrate(null) // Убираем вибрацию из уведомления
            .build()

        android.util.Log.d("AlarmReceiver", "📢 Showing notification with ID=$NOTIFICATION_ID")
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        // Проверяем, что канал существует
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = notificationManager.getNotificationChannel(CHANNEL_ID)
            android.util.Log.d("AlarmReceiver", "📢 Channel status: ${channel?.importance}")
        }

        notificationManager.notify(NOTIFICATION_ID, notification)
        android.util.Log.d("AlarmReceiver", "✅ Notification posted successfully")
    }

    private fun createNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Будильники",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Уведомления о срабатывании будильника"
                setSound(null, null) // Звук воспроизводится отдельно
                enableVibration(false) // Вибрация управляется отдельно
            }

            val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun handleDismiss(context: Context, intent: Intent) {
        val alarmId = intent.getIntExtra("alarmId", 0)

        // Убираем уведомление
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.cancel(NOTIFICATION_ID)

        // Отправляем событие в Flutter
        try {
            val engine = io.flutter.embedding.engine.FlutterEngineCache.getInstance().get("main_engine")
            engine?.dartExecutor?.binaryMessenger?.let { messenger ->
                val alarmChannel = io.flutter.plugin.common.MethodChannel(messenger, "com.alarm.alarm_app/alarm")
                alarmChannel.invokeMethod("alarmDismissed", alarmId)
            }
        } catch (e: Exception) {
            android.util.Log.e("AlarmReceiver", "Failed to send dismiss event to Flutter", e)
        }

        android.util.Log.d("AlarmReceiver", "✅ Alarm dismissed")
    }

    private fun handleSnooze(context: Context, intent: Intent) {
        val alarmId = intent.getIntExtra("alarmId", 0)

        // Убираем уведомление
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.cancel(NOTIFICATION_ID)

        // Отправляем событие в Flutter
        try {
            val engine = io.flutter.embedding.engine.FlutterEngineCache.getInstance().get("main_engine")
            engine?.dartExecutor?.binaryMessenger?.let { messenger ->
                val alarmChannel = io.flutter.plugin.common.MethodChannel(messenger, "com.alarm.alarm_app/alarm")
                alarmChannel.invokeMethod("alarmSnoozed", alarmId)
            }
        } catch (e: Exception) {
            android.util.Log.e("AlarmReceiver", "Failed to send snooze event to Flutter", e)
        }

        android.util.Log.d("AlarmReceiver", "✅ Alarm snoozed")
    }
}
