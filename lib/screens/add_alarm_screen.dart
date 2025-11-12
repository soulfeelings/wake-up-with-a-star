import 'package:flutter/material.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';
import '../widgets/diagonal_time_picker.dart';
import 'voice_selection_screen.dart';

class AddAlarmScreen extends StatefulWidget {
  final Alarm? alarm;

  const AddAlarmScreen({super.key, this.alarm});

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  late TimeOfDay selectedTime;
  late TextEditingController labelController;
  late Set<int> selectedDays;
  late String selectedVoiceId;
  late double volume;

  @override
  void initState() {
    super.initState();
    if (widget.alarm != null) {
      selectedTime = TimeOfDay.fromDateTime(widget.alarm!.time);
      labelController = TextEditingController(text: widget.alarm!.label);
      selectedDays = widget.alarm!.repeatDays.toSet();
      selectedVoiceId = widget.alarm!.voiceId;
      volume = widget.alarm!.volume.toDouble();
    } else {
      selectedTime = TimeOfDay.now();
      labelController = TextEditingController();
      selectedDays = {};
      selectedVoiceId = celebrityVoices.first.id;
      volume = 50;
    }
  }

  @override
  void dispose() {
    labelController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppTheme.surfaceColor,
              hourMinuteTextColor: AppTheme.textPrimary,
              dialHandColor: AppTheme.primaryColor,
              dialBackgroundColor: AppTheme.cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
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
      });
    }
  }

  void _saveAlarm() {
    final now = DateTime.now();
    final alarmTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final alarm = Alarm(
      id: widget.alarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      time: alarmTime,
      label: labelController.text,
      isEnabled: widget.alarm?.isEnabled ?? true,
      repeatDays: selectedDays.toList()..sort(),
      voiceId: selectedVoiceId,
      volume: volume.toInt(),
    );

    Navigator.pop(context, alarm);
  }

  @override
  Widget build(BuildContext context) {
    final voice = celebrityVoices.firstWhere((v) => v.id == selectedVoiceId);
    const dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm == null ? 'Новый будильник' : 'Изменить будильник'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saveAlarm,
            child: const Text(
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
          // Виджет выбора времени с диагональным разделителем
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Text(
                  '${selectedTime.hour.toString().padLeft(2, '0')} ${selectedTime.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 56,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 8,
                      ),
                ),
                const SizedBox(height: 24),
                DiagonalTimePicker(
                  initialTime: selectedTime,
                  onTimeChanged: (time) {
                    setState(() {
                      selectedTime = time;
                    });
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: labelController,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Например: Утренняя пробежка',
              prefixIcon: Icon(Icons.label_outline),
            ),
          ),
          const SizedBox(height: 24),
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
                  color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Text(
            'Голос знаменитости',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: InkWell(
              onTap: _selectVoice,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CelebrityAvatar(
                      imageUrl: voice.imageUrl,
                      name: voice.name,
                      size: 50,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voice.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            voice.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Громкость: ${volume.toInt()}%',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Slider(
            value: volume,
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppTheme.primaryColor,
            inactiveColor: AppTheme.surfaceColor,
            onChanged: (value) {
              setState(() {
                volume = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
