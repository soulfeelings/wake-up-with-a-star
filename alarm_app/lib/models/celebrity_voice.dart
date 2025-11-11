class CelebrityVoice {
  final String id;
  final String name;
  final String photoUrl;
  final String wakeUpTime;
  final List<AudioSample> freeSamples;
  final int totalSoundsCount;
  final bool isSubscribed;
  final double subscriptionPrice;
  final String currency;
  final String description;

  CelebrityVoice({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.wakeUpTime,
    required this.freeSamples,
    required this.totalSoundsCount,
    this.isSubscribed = false,
    this.subscriptionPrice = 4.99,
    this.currency = '\$',
    this.description = '',
  });

  int get freeSamplesCount => freeSamples.length;
  int get premiumSoundsCount => totalSoundsCount - freeSamplesCount;

  CelebrityVoice copyWith({
    String? id,
    String? name,
    String? photoUrl,
    String? wakeUpTime,
    List<AudioSample>? freeSamples,
    int? totalSoundsCount,
    bool? isSubscribed,
    double? subscriptionPrice,
    String? currency,
    String? description,
  }) {
    return CelebrityVoice(
      id: id ?? this.id,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      freeSamples: freeSamples ?? this.freeSamples,
      totalSoundsCount: totalSoundsCount ?? this.totalSoundsCount,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      subscriptionPrice: subscriptionPrice ?? this.subscriptionPrice,
      currency: currency ?? this.currency,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'photoUrl': photoUrl,
      'wakeUpTime': wakeUpTime,
      'freeSamples': freeSamples.map((s) => s.toJson()).toList(),
      'totalSoundsCount': totalSoundsCount,
      'isSubscribed': isSubscribed,
      'subscriptionPrice': subscriptionPrice,
      'currency': currency,
      'description': description,
    };
  }

  factory CelebrityVoice.fromJson(Map<String, dynamic> json) {
    return CelebrityVoice(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photoUrl'] as String,
      wakeUpTime: json['wakeUpTime'] as String,
      freeSamples: (json['freeSamples'] as List)
          .map((s) => AudioSample.fromJson(s as Map<String, dynamic>))
          .toList(),
      totalSoundsCount: json['totalSoundsCount'] as int,
      isSubscribed: json['isSubscribed'] as bool? ?? false,
      subscriptionPrice: (json['subscriptionPrice'] as num?)?.toDouble() ?? 4.99,
      currency: json['currency'] as String? ?? '\$',
      description: json['description'] as String? ?? '',
    );
  }
}

class AudioSample {
  final String id;
  final String title;
  final String audioUrl;
  final int durationSeconds;

  AudioSample({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.durationSeconds,
  });

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'audioUrl': audioUrl,
      'durationSeconds': durationSeconds,
    };
  }

  factory AudioSample.fromJson(Map<String, dynamic> json) {
    return AudioSample(
      id: json['id'] as String,
      title: json['title'] as String,
      audioUrl: json['audioUrl'] as String,
      durationSeconds: json['durationSeconds'] as int,
    );
  }
}
