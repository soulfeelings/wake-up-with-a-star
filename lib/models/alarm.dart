class Alarm {
  final String id;
  final DateTime time;
  final String label;
  final bool isEnabled;
  final List<int> repeatDays;
  final String voiceId;
  final String? audioVariantId;
  final int volume;
  final String? userId;

  const Alarm({
    required this.id,
    required this.time,
    required this.label,
    required this.isEnabled,
    required this.repeatDays,
    required this.voiceId,
    this.audioVariantId,
    this.volume = 50,
    this.userId,
  });

  Alarm copyWith({
    String? id,
    DateTime? time,
    String? label,
    bool? isEnabled,
    List<int>? repeatDays,
    String? voiceId,
    String? audioVariantId,
    int? volume,
    String? userId,
  }) {
    return Alarm(
      id: id ?? this.id,
      time: time ?? this.time,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      voiceId: voiceId ?? this.voiceId,
      audioVariantId: audioVariantId ?? this.audioVariantId,
      volume: volume ?? this.volume,
      userId: userId ?? this.userId,
    );
  }

  Map<String, dynamic> toJson() {
    final json = {
      'id': id,
      'time': '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00',
      'label': label,
      'is_enabled': isEnabled,
      'repeat_days': repeatDays,
      'voice_id': voiceId,
      'volume': volume,
      'user_id': userId,
    };

    // Добавляем audio_variant_id только если он не null
    if (audioVariantId != null) {
      json['audio_variant_id'] = audioVariantId;
    }

    return json;
  }

  factory Alarm.fromJson(Map<String, dynamic> json) {
    final timeString = json['time'] as String;
    final timeParts = timeString.split(':');
    final now = DateTime.now();

    return Alarm(
      id: json['id'] as String,
      time: DateTime(now.year, now.month, now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1])
      ),
      label: json['label'] as String,
      isEnabled: json['is_enabled'] as bool,
      repeatDays: (json['repeat_days'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList() ?? [],
      voiceId: json['voice_id'] as String,
      audioVariantId: json['audio_variant_id'] as String?,
      volume: json['volume'] as int? ?? 50,
      userId: json['user_id'] as String?,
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
