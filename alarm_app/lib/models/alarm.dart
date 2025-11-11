class Alarm {
  final String id;
  final DateTime time;
  final String label;
  final bool isEnabled;
  final List<int> repeatDays;
  final String voiceId;
  final int volume;

  const Alarm({
    required this.id,
    required this.time,
    required this.label,
    required this.isEnabled,
    required this.repeatDays,
    required this.voiceId,
    this.volume = 50,
  });

  Alarm copyWith({
    String? id,
    DateTime? time,
    String? label,
    bool? isEnabled,
    List<int>? repeatDays,
    String? voiceId,
    int? volume,
  }) {
    return Alarm(
      id: id ?? this.id,
      time: time ?? this.time,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      voiceId: voiceId ?? this.voiceId,
      volume: volume ?? this.volume,
    );
  }

  String get formattedTime {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get repeatDaysString {
    if (repeatDays.isEmpty) return 'Однократно';
    if (repeatDays.length == 7) return 'Каждый день';

    const dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return repeatDays.map((day) => dayNames[day]).join(', ');
  }
}
