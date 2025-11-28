import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import '../theme/app_theme.dart';

/// Виджет для настройки громкости будильника
///
/// Включает слайдер и кнопку предпрослушивания звука
class VolumeSlider extends StatefulWidget {
  final double volume;
  final ValueChanged<double> onVolumeChanged;
  final String? audioPath;

  const VolumeSlider({
    super.key,
    required this.volume,
    required this.onVolumeChanged,
    this.audioPath,
  });

  @override
  State<VolumeSlider> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<VolumeSlider> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _volumeDebounceTimer;
  bool _isPlaying = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    _volumeDebounceTimer?.cancel();
    super.dispose();
  }

  void _onVolumeChanged(double newVolume) {
    widget.onVolumeChanged(newVolume);

    // Обновляем громкость плеера с дебаунсом
    _volumeDebounceTimer?.cancel();
    _volumeDebounceTimer = Timer(const Duration(milliseconds: 100), () {
      _audioPlayer.setVolume(newVolume / 100.0);
    });
  }

  Future<void> _togglePreview() async {
    if (widget.audioPath == null) return;

    if (_isPlaying) {
      await _audioPlayer.stop();
      setState(() => _isPlaying = false);
    } else {
      try {
        await _audioPlayer.setVolume(widget.volume / 100.0);
        await _audioPlayer.play(AssetSource(widget.audioPath!));
        setState(() => _isPlaying = true);

        // Останавливаем через 3 секунды
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _isPlaying) {
            _audioPlayer.stop();
            setState(() => _isPlaying = false);
          }
        });
      } catch (e) {
        debugPrint('Error playing preview: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Громкость',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textPrimary,
                  ),
            ),
            const Spacer(),
            Text(
              '${widget.volume.toInt()}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (widget.audioPath != null) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: _togglePreview,
                icon: Icon(
                  _isPlaying ? Icons.stop : Icons.play_arrow,
                  color: AppTheme.primaryColor,
                ),
                tooltip: _isPlaying ? 'Остановить' : 'Прослушать',
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: AppTheme.textSecondary.withValues(alpha: 0.2),
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withValues(alpha: 0.2),
            trackHeight: 4,
          ),
          child: Slider(
            value: widget.volume,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: _onVolumeChanged,
          ),
        ),
      ],
    );
  }
}
