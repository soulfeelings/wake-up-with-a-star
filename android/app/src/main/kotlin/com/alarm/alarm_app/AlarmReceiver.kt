package com.alarm.alarm_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        android.util.Log.d("AlarmReceiver", "🔔 Alarm received!")

        // Получаем данные будильника
        val audioPath = intent.getStringExtra("audioPath")
        val volume = intent.getFloatExtra("volume", 1.0f)
        val vibrate = intent.getBooleanExtra("vibrate", true)
        val alarmId = intent.getIntExtra("alarmId", 0)

        android.util.Log.d("AlarmReceiver", "📋 Data: alarmId=$alarmId, audioPath=$audioPath, volume=$volume, vibrate=$vibrate")

        if (audioPath == null) {
            android.util.Log.e("AlarmReceiver", "❌ audioPath is NULL! Cannot start alarm.")
            return
        }

        // Создаем Intent для запуска AlarmActivity
        val alarmIntent = Intent(context, AlarmActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_NO_USER_ACTION
            putExtra(AlarmActivity.EXTRA_AUDIO_PATH, audioPath)
            putExtra(AlarmActivity.EXTRA_VOLUME, volume)
            putExtra(AlarmActivity.EXTRA_VIBRATE, vibrate)
            putExtra(AlarmActivity.EXTRA_ALARM_ID, alarmId)
        }

        android.util.Log.d("AlarmReceiver", "🚀 Starting AlarmActivity...")
        // Запускаем Activity
        context.startActivity(alarmIntent)
    }
}
