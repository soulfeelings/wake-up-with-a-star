import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../providers/alarm_provider.dart';
import '../services/simple_auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/snackbar_utils.dart';
import 'voice_selection_screen.dart';
import 'audio_track_selection_screen.dart';
import '../widgets/diagonal_time_picker.dart';

class AddAlarmScreen extends ConsumerStatefulWidget {
  final Alarm? alarm;

  const AddAlarmScreen({super.key, this.alarm});

  @override
  ConsumerState<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends ConsumerState<AddAlarmScreen> {
  final SimpleAuthService _authService = SimpleAuthService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _volumeDebounceTimer;

  late TextEditingController labelController;
  late TextEditingController verbController;
  late Set<int> selectedDays;
  late String selectedVoiceId;
  String? selectedAudioVariantId;
  late double volume;
  late TimeOfDay selectedTime;
  bool _isSaving = false;
  bool _hasPremium = false;
  bool _showTimePicker = false;

  @override
  void initState() {
    super.initState();
    if (widget.alarm != null) {
      labelController = TextEditingController(text: widget.alarm!.label);
      // Извлекаем глагол из названия, если оно в формате "[глагол] с [имя]"
      final labelParts = widget.alarm!.label.split(' с ');
      verbController = TextEditingController(
          text: labelParts.isNotEmpty ? labelParts[0] : '');
      selectedDays = widget.alarm!.repeatDays.toSet();
      selectedVoiceId = widget.alarm!.voiceId;
      selectedAudioVariantId = widget.alarm!.audioVariantId;
      volume = widget.alarm!.volume.toDouble();
      selectedTime = TimeOfDay(
          hour: widget.alarm!.time.hour, minute: widget.alarm!.time.minute);
    } else {
      labelController = TextEditingController();
      verbController = TextEditingController();
      selectedDays = {};
      selectedVoiceId = celebrityVoices.first.id;
      selectedAudioVariantId = null;
      volume = 50;
      // По умолчанию используем время знаменитости
      final celebrity =
          getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
      selectedTime = TimeOfDay(
          hour: celebrity.todayWakeUpDateTime.hour,
          minute: celebrity.todayWakeUpDateTime.minute);
    }
    _loadPremiumStatus();
  }

  Future<void> _loadPremiumStatus() async {
    // TODO: Load actual premium status from user profile
    // For now, set to false
    setState(() {
      _hasPremium = false;
    });
  }

  @override
  void dispose() {
    labelController.dispose();
    verbController.dispose();
    _audioPlayer.dispose();
    _volumeDebounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _selectVoice() async {
    final voiceId = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => VoiceSelectionScreen(
          selectedVoiceId: selectedVoiceId,
        ),
      ),
    );

    if (voiceId != null) {
      setState(() {
        selectedVoiceId = voiceId;
        // Reset audio variant when changing celebrity
        selectedAudioVariantId = null;
      });
    }
  }

  Future<void> _selectAudioTrack() async {
    final celebrity =
        getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;

    final audioVariantId = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => AudioTrackSelectionScreen(
          celebrity: celebrity,
          selectedAudioVariantId: selectedAudioVariantId,
          hasPremium: _hasPremium,
        ),
      ),
    );

    if (audioVariantId != null) {
      setState(() {
        selectedAudioVariantId = audioVariantId;
      });
    }
  }

  Future<void> _saveAlarm() async {
    if (_isSaving) return;

    final userId = await _authService.getCurrentUserId();

    // Проверяем, не пытается ли пользователь использовать премиум трек без подписки
    if (selectedAudioVariantId != null && userId == null) {
      final celebrity =
          getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
      final selectedVariant = celebrity.audioVariants.firstWhere(
        (v) => v.id == selectedAudioVariantId,
        orElse: () => celebrity.audioVariants.first,
      );

      if (selectedVariant.isPremium) {
        if (mounted) {
          SnackBarUtils.showError(context,
              'Войдите в аккаунт и оформите подписку для использования премиум треков');
        }
        return;
      }
    }

    setState(() => _isSaving = true);

    // Get wake up time from selected celebrity
    final celebrity =
        getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
    // Используем выбранное время пользователем
    final now = DateTime.now();
    final alarmTime = DateTime(
        now.year, now.month, now.day, selectedTime.hour, selectedTime.minute);

    // Формируем label из глагола + имя знаменитости
    String finalLabel;
    if (verbController.text.trim().isNotEmpty) {
      finalLabel = '${verbController.text.trim()} с ${celebrity.name}';
    } else {
      finalLabel = celebrity.name;
    }

    final alarm = Alarm(
      id: widget.alarm?.id ?? '',
      time: alarmTime,
      label: finalLabel,
      isEnabled: widget.alarm?.isEnabled ?? true,
      repeatDays: selectedDays.toList()..sort(),
      voiceId: selectedVoiceId,
      audioVariantId: selectedAudioVariantId,
      volume: volume.toInt(),
      userId: userId ?? '',
    );

    try {
      if (widget.alarm != null) {
        // Обновление существующего будильника
        final updates = {
          'time':
              '${alarm.time.hour.toString().padLeft(2, '0')}:${alarm.time.minute.toString().padLeft(2, '0')}:00',
          'label': alarm.label,
          'repeat_days': alarm.repeatDays,
          'voice_id': alarm.voiceId,
          'volume': alarm.volume,
        };

        // Добавляем audio_variant_id только если он не null
        if (alarm.audioVariantId != null) {
          updates['audio_variant_id'] = alarm.audioVariantId!;
        }

        await ref.read(alarmsProvider.notifier).updateAlarm(alarm.id, updates);

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'Будильник обновлён');
          Navigator.pop(context);
        }
      } else {
        // Создание нового будильника
        await ref.read(alarmsProvider.notifier).createAlarm(alarm);

        if (mounted) {
          SnackBarUtils.showSuccess(context, 'Будильник создан');
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        SnackBarUtils.showError(context, 'Ошибка: $e');
      }
    }
  }

  Future<void> _showDeleteDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Удалить будильник?'),
          content: const Text('Это действие нельзя отменить.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.errorColor,
              ),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && widget.alarm != null) {
      setState(() => _isSaving = true);
      try {
        await ref.read(alarmsProvider.notifier).deleteAlarm(widget.alarm!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Будильник удалён'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка при удалении: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  Future<void> _playVolumePreview() async {
    // Отменяем предыдущий таймер если он был
    _volumeDebounceTimer?.cancel();

    // Получаем путь к аудиофайлу
    final celebrity =
        getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
    String audioPath;

    if (selectedAudioVariantId != null) {
      try {
        final audioVariant = celebrity.audioVariants.firstWhere(
          (v) => v.id == selectedAudioVariantId,
        );
        audioPath = audioVariant.audioPath;
      } catch (_) {
        // Если вариант не найден, используем первый доступный
        final freeVariants =
            celebrity.audioVariants.where((v) => !v.isPremium).toList();
        audioPath = freeVariants.isNotEmpty
            ? freeVariants.first.audioPath
            : celebrity.audioVariants.first.audioPath;
      }
    } else {
      // Используем первую бесплатную аудиодорожку по умолчанию
      final freeVariants =
          celebrity.audioVariants.where((v) => !v.isPremium).toList();
      audioPath = freeVariants.isNotEmpty
          ? freeVariants.first.audioPath
          : celebrity.audioVariants.first.audioPath;
    }

    try {
      // Останавливаем текущее воспроизведение
      await _audioPlayer.stop();

      // Устанавливаем громкость
      await _audioPlayer.setVolume(volume / 100.0);

      // Воспроизводим аудио
      await _audioPlayer
          .play(AssetSource(audioPath.replaceFirst('assets/', '')));

      // Автоматически останавливаем через 3 секунды
      _volumeDebounceTimer = Timer(const Duration(seconds: 3), () async {
        await _audioPlayer.stop();
      });
    } catch (e) {
      print('Error playing volume preview: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final celebrity =
        getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
    const dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm == null
            ? 'Выбрать знаменитость'
            : 'Изменить будильник'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (widget.alarm != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isSaving ? null : _showDeleteDialog,
              tooltip: 'Удалить будильник',
            ),
          TextButton(
            onPressed: _isSaving ? null : _saveAlarm,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    ),
                  )
                : const Text(
                    'Сохранить',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Celebrity card with wake up time
          _buildCelebrityCard(celebrity),
          const SizedBox(height: 24),

          // Audio track selection
          _buildAudioTrackSelector(celebrity),
          const SizedBox(height: 24),

          // Time picker toggle button
          _buildTimePickerToggle(),
          const SizedBox(height: 16),

          // Time picker (collapsible)
          if (_showTimePicker)
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: DiagonalTimePicker(
                initialTime: selectedTime,
                onTimeChanged: (time) {
                  setState(() {
                    selectedTime = time;
                  });
                },
              ),
            ),

          // Verb input
          TextField(
            controller: verbController,
            decoration: InputDecoration(
              labelText: verbController.text.trim().isEmpty
                  ? 'Встаем с ${celebrity.name}'
                  : '${verbController.text.trim()} с ${celebrity.name}',
              hintText: 'Глагол',
              prefixIcon: const Icon(Icons.label_outline),
              helperMaxLines: 2,
            ),
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) {
              setState(() {}); // Обновляем UI при изменении текста
            },
          ),
          const SizedBox(height: 24),

          // Repeat days
          Text(
            'Повтор',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: List.generate(7, (index) {
              final isSelected = selectedDays.contains(index);
              return FilterChip(
                label: Text(dayNames[index]),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedDays.add(index);
                    } else {
                      selectedDays.remove(index);
                    }
                  });
                },
                backgroundColor: AppTheme.surfaceColor,
                selectedColor: AppTheme.primaryColor,
                checkmarkColor: AppTheme.textPrimary,
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              );
            }),
          ),
          const SizedBox(height: 24),

          // Volume
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Громкость: ${volume.toInt()}%',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Icon(
                volume > 66
                    ? Icons.volume_up
                    : volume > 33
                        ? Icons.volume_down
                        : Icons.volume_mute,
                color: AppTheme.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: volume,
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppTheme.primaryColor,
            inactiveColor: AppTheme.surfaceColor,
            onChanged: (value) async {
              setState(() {
                volume = value;
              });
              // Отменяем таймер автоостановки пока перетаскиваем
              _volumeDebounceTimer?.cancel();

              // Обновляем громкость в реальном времени
              await _audioPlayer.setVolume(value / 100.0);

              // Если аудио еще не играет - запускаем
              if (_audioPlayer.state != PlayerState.playing) {
                final celebrity =
                    getCelebrityById(selectedVoiceId) ?? celebrityVoices.first;
                String audioPath;

                if (selectedAudioVariantId != null) {
                  try {
                    final audioVariant = celebrity.audioVariants.firstWhere(
                      (v) => v.id == selectedAudioVariantId,
                    );
                    audioPath = audioVariant.audioPath;
                  } catch (_) {
                    final freeVariants = celebrity.audioVariants
                        .where((v) => !v.isPremium)
                        .toList();
                    audioPath = freeVariants.isNotEmpty
                        ? freeVariants.first.audioPath
                        : celebrity.audioVariants.first.audioPath;
                  }
                } else {
                  final freeVariants = celebrity.audioVariants
                      .where((v) => !v.isPremium)
                      .toList();
                  audioPath = freeVariants.isNotEmpty
                      ? freeVariants.first.audioPath
                      : celebrity.audioVariants.first.audioPath;
                }

                try {
                  await _audioPlayer
                      .play(AssetSource(audioPath.replaceFirst('assets/', '')));
                } catch (e) {
                  print('Error playing audio: $e');
                }
              }
            },
            onChangeEnd: (value) {
              // Когда отпускаем ползунок - запускаем таймер на 3 секунды
              _volumeDebounceTimer?.cancel();
              _volumeDebounceTimer =
                  Timer(const Duration(seconds: 3), () async {
                await _audioPlayer.stop();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCelebrityCard(CelebrityVoice celebrity) {
    return GestureDetector(
      onTap: _selectVoice,
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Celebrity image
              _buildCelebrityImage(celebrity),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.85),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top badge - только кнопка "Изменить"
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swap_horiz,
                                color: Colors.white,
                                size: 16,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Изменить',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Celebrity info - только имя
                    Text(
                      celebrity.name,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 16),

                    // Wake up time - prominent display
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.alarm,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Встаёт каждый день в',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                celebrity.wakeUpTime,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCelebrityImage(CelebrityVoice celebrity) {
    if (celebrity.imageUrl.startsWith('http')) {
      return Image.network(
        celebrity.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(celebrity),
      );
    } else if (celebrity.imageUrl.startsWith('assets/') ||
        celebrity.imageUrl.contains('alarm_app/assets/')) {
      final assetPath = celebrity.imageUrl.replaceFirst('alarm_app/', '');
      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholder(celebrity),
      );
    } else {
      return _buildPlaceholder(celebrity);
    }
  }

  Widget _buildPlaceholder(CelebrityVoice celebrity) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor.withOpacity(0.8),
            AppTheme.secondaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Center(
        child: Text(
          celebrity.name.split(' ').map((n) => n[0]).take(2).join(),
          style: const TextStyle(
            fontSize: 80,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildAudioTrackSelector(CelebrityVoice celebrity) {
    // Find selected audio variant
    AudioVariant? selectedVariant;
    if (selectedAudioVariantId != null) {
      try {
        selectedVariant = celebrity.audioVariants.firstWhere(
          (v) => v.id == selectedAudioVariantId,
        );
      } catch (_) {
        selectedVariant = null;
      }
    }

    final freeTracksCount =
        celebrity.audioVariants.where((v) => !v.isPremium).length;
    final premiumTracksCount =
        celebrity.audioVariants.where((v) => v.isPremium).length;

    return GestureDetector(
      onTap: _selectAudioTrack,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.audiotrack,
                color: AppTheme.primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Аудиодорожка',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  if (selectedVariant != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedVariant.title,
                            style: const TextStyle(
                              color: AppTheme.successColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (selectedVariant.isPremium)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.amber.shade600,
                                  Colors.orange.shade700,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'PRO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    )
                  else
                    const Text(
                      'Не выбрана (по умолчанию)',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '$freeTracksCount бесплатных, $premiumTracksCount премиум',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePickerToggle() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showTimePicker = !_showTimePicker;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.access_time,
                color: AppTheme.primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Время будильника',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: AppTheme.successColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              _showTimePicker ? Icons.expand_less : Icons.expand_more,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
