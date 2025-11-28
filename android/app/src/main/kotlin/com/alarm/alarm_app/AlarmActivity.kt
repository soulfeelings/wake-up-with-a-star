package com.alarm.alarm_app

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.*
import android.view.WindowManager

class AlarmActivity : Activity() {
    companion object {
        const val EXTRA_ALARM_ID = "EXTRA_ALARM_ID"
        const val EXTRA_AUDIO_PATH = "EXTRA_AUDIO_PATH"
        const val EXTRA_VOLUME = "EXTRA_VOLUME"
        const val EXTRA_VIBRATE = "EXTRA_VIBRATE"

        // Статические переменные для хранения состояния будильника
        var mediaPlayer: MediaPlayer? = null
        var vibrator: Vibrator? = null
        var wakeLock: PowerManager.WakeLock? = null

        fun stopAlarmSound() {
            android.util.Log.d("AlarmActivity", "🔕 Stopping alarm sound...")
            mediaPlayer?.apply {
                if (isPlaying) {
                    stop()
                }
                release()
            }
            mediaPlayer = null

            vibrator?.cancel()
            vibrator = null

            wakeLock?.release()
            wakeLock = null
            android.util.Log.d("AlarmActivity", "✅ Alarm sound stopped")
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        android.util.Log.d("AlarmActivity", "🚀 AlarmActivity onCreate")

        // Получаем данные будильника из Intent
        val audioPath = intent.getStringExtra(EXTRA_AUDIO_PATH)
        val volume = intent.getFloatExtra(EXTRA_VOLUME, 1.0f)
        val shouldVibrate = intent.getBooleanExtra(EXTRA_VIBRATE, true)
        val alarmId = intent.getIntExtra(EXTRA_ALARM_ID, 0)

        android.util.Log.d("AlarmActivity", "📋 Alarm data: ID=$alarmId, audioPath=$audioPath, volume=$volume, vibrate=$shouldVibrate")

        // Получаем WakeLock чтобы разбудить устройство
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(
            PowerManager.FULL_WAKE_LOCK or
            PowerManager.ACQUIRE_CAUSES_WAKEUP or
            PowerManager.ON_AFTER_RELEASE,
            "AlarmApp::WakeLock"
        )
        wakeLock?.acquire(10 * 60 * 1000L) // 10 минут
        android.util.Log.d("AlarmActivity", "✅ WakeLock acquired")

        // Запускаем звук
        if (audioPath != null) {
            android.util.Log.d("AlarmActivity", "🔊 Starting audio playback...")
            playAlarmSound(audioPath, volume)
        } else {
            android.util.Log.e("AlarmActivity", "❌ Audio path is NULL!")
        }

        // Запускаем вибрацию
        if (shouldVibrate) {
            android.util.Log.d("AlarmActivity", "📳 Starting vibration...")
            startVibration()
        }

        // Включаем экран и показываем поверх экрана блокировки
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }

        // Разблокируем клавиатуру если нужно
        val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            keyguardManager.requestDismissKeyguard(this, null)
        }

        // Немедленно запускаем MainActivity с маршрутом будильника
        android.util.Log.d("AlarmActivity", "🚀 Launching MainActivity with alarm route...")
        val mainIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            action = "ALARM_RINGING"
            putExtra(EXTRA_ALARM_ID, alarmId)
        }

        startActivity(mainIntent)

        // Закрываем AlarmActivity, так как она больше не нужна
        finish()
    }

    private fun playAlarmSound(audioPath: String, volume: Float) {
        try {
            android.util.Log.d("AlarmActivity", "🔊 Attempting to play audio: $audioPath at volume $volume")

            // Останавливаем предыдущий плеер если был
            mediaPlayer?.release()

            mediaPlayer = MediaPlayer().apply {
                // КРИТИЧНО: Устанавливаем режим ALARM для максимального приоритета
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )

                // Устанавливаем источник звука из assets
                val assetManager = assets
                android.util.Log.d("AlarmActivity", "📂 Opening asset file: $audioPath")

                try {
                    val afd = assetManager.openFd(audioPath)
                    setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                    android.util.Log.d("AlarmActivity", "✅ Asset file opened successfully")
                } catch (e: Exception) {
                    android.util.Log.e("AlarmActivity", "❌ Failed to open asset: $audioPath", e)
                    throw e
                }

                isLooping = true
                setVolume(volume, volume)

                android.util.Log.d("AlarmActivity", "🎵 Preparing MediaPlayer...")
                prepare()

                android.util.Log.d("AlarmActivity", "▶️ Starting playback...")
                start()

                android.util.Log.d("AlarmActivity", "✅ Audio is now playing! isPlaying=${isPlaying}")
            }
        } catch (e: Exception) {
            android.util.Log.e("AlarmActivity", "❌ CRITICAL ERROR playing alarm sound", e)
            e.printStackTrace()
        }
    }

    private fun startVibration() {
        vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vibratorManager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            vibratorManager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        // Паттерн вибрации: [задержка, вибрация, пауза, вибрация, ...]
        val pattern = longArrayOf(0, 1000, 1000)

        vibrator?.let {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                it.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                it.vibrate(pattern, 0)
            }
        }
    }

}

