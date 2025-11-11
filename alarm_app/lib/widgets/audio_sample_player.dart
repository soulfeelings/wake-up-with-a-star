import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';

class AudioSamplePlayer extends StatefulWidget {
  final AudioSample sample;
  final bool isLocked;

  const AudioSamplePlayer({
    Key? key,
    required this.sample,
    this.isLocked = false,
  }) : super(key: key);

  @override
  State<AudioSamplePlayer> createState() => _AudioSamplePlayerState();
}

class _AudioSamplePlayerState extends State<AudioSamplePlayer> {
  bool isPlaying = false;
  double playbackProgress = 0.0;

  void _togglePlayback() {
    if (widget.isLocked) return;

    setState(() {
      isPlaying = !isPlaying;
    });

    // TODO: Implement actual audio playback
    // For now, simulate playback
    if (isPlaying) {
      _simulatePlayback();
    }
  }

  void _simulatePlayback() {
    // Simulate audio playback progress
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && isPlaying) {
        setState(() {
          playbackProgress += 0.01;
          if (playbackProgress >= 1.0) {
            playbackProgress = 0.0;
            isPlaying = false;
          } else {
            _simulatePlayback();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: widget.isLocked ? Colors.grey.shade100 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isLocked ? Colors.grey.shade300 : Colors.deepPurple.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Play button
              GestureDetector(
                onTap: _togglePlayback,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.isLocked
                        ? Colors.grey.shade300
                        : Colors.deepPurple,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.isLocked
                        ? Icons.lock
                        : (isPlaying ? Icons.pause : Icons.play_arrow),
                    color: widget.isLocked ? Colors.grey.shade600 : Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Audio info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.sample.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.isLocked
                            ? Colors.grey.shade600
                            : Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.sample.formattedDuration,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (widget.isLocked) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 12,
                                  color: Colors.amber.shade700,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Premium',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Waveform icon
              if (!widget.isLocked)
                Icon(
                  Icons.graphic_eq,
                  color: isPlaying ? Colors.deepPurple : Colors.grey.shade400,
                  size: 32,
                ),
            ],
          ),
          // Progress bar
          if (isPlaying || playbackProgress > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: playbackProgress,
                  backgroundColor: Colors.deepPurple.shade50,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.deepPurple),
                  minHeight: 4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
