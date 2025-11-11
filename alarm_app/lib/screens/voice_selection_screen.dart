import 'package:flutter/material.dart';
import '../models/celebrity_voice.dart';
import '../theme/app_theme.dart';

class VoiceSelectionScreen extends StatefulWidget {
  final String selectedVoiceId;

  const VoiceSelectionScreen({
    super.key,
    required this.selectedVoiceId,
  });

  @override
  State<VoiceSelectionScreen> createState() => _VoiceSelectionScreenState();
}

class _VoiceSelectionScreenState extends State<VoiceSelectionScreen> {
  late String selectedId;

  @override
  void initState() {
    super.initState();
    selectedId = widget.selectedVoiceId;
  }

  @override
  Widget build(BuildContext context) {
    final groupedVoices = <String, List<CelebrityVoice>>{};
    for (var voice in celebrityVoices) {
      groupedVoices.putIfAbsent(voice.category, () => []).add(voice);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выберите голос'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: groupedVoices.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                child: Text(
                  entry.key,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.secondaryColor,
                      ),
                ),
              ),
              ...entry.value.map((voice) => _VoiceCard(
                    voice: voice,
                    isSelected: voice.id == selectedId,
                    onTap: () {
                      setState(() {
                        selectedId = voice.id;
                      });
                      Navigator.pop(context, voice.id);
                    },
                  )),
              const SizedBox(height: 8),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _VoiceCard extends StatelessWidget {
  final CelebrityVoice voice;
  final bool isSelected;
  final VoidCallback onTap;

  const _VoiceCard({
    required this.voice,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: isSelected
                ? Border.all(color: AppTheme.primaryColor, width: 2)
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    voice.imageUrl,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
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
                    const SizedBox(height: 4),
                    Text(
                      voice.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
