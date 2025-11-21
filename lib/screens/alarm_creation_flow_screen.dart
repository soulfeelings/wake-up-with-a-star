import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alarm.dart';
import '../models/celebrity_voice.dart';
import '../providers/alarm_provider.dart';
import '../services/simple_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/celebrity_avatar.dart';

class AlarmCreationFlowScreen extends ConsumerStatefulWidget {
  final Alarm? alarm;

  const AlarmCreationFlowScreen({super.key, this.alarm});

  @override
  ConsumerState<AlarmCreationFlowScreen> createState() => _AlarmCreationFlowScreenState();
}

class _AlarmCreationFlowScreenState extends ConsumerState<AlarmCreationFlowScreen> {
  final SimpleAuthService _authService = SimpleAuthService();
  final PageController _pageController = PageController();

  int _currentStep = 0;
  late String? selectedVoiceId;
  String? selectedAudioVariantId;
  late TextEditingController labelController;
  late Set<int> selectedDays;
  late double volume;
  bool _isSaving = false;
  bool _hasPremium = false;

  @override
  void initState() {
    super.initState();
    if (widget.alarm != null) {
      // Редактирование существующего будильника
      selectedVoiceId = widget.alarm!.voiceId;
      selectedAudioVariantId = widget.alarm!.audioVariantId;
      labelController = TextEditingController(text: widget.alarm!.label);
      selectedDays = widget.alarm!.repeatDays.toSet();
      volume = widget.alarm!.volume.toDouble();
      // Начинаем со второго шага при редактировании
      _currentStep = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pageController.jumpToPage(1);
      });
    } else {
      // Создание нового будильника
      selectedVoiceId = null;
      selectedAudioVariantId = null;
      labelController = TextEditingController();
      selectedDays = {};
      volume = 50;
    }
    _loadPremiumStatus();
  }

  Future<void> _loadPremiumStatus() async {
    setState(() {
      _hasPremium = false;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    labelController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceedFromCurrentStep() {
    switch (_currentStep) {
      case 0:
        return selectedVoiceId != null;
      case 1:
        return true; // Audio track is optional
      case 2:
        return true; // Settings are optional
      default:
        return false;
    }
  }

  Future<void> _saveAlarm() async {
    if (_isSaving || selectedVoiceId == null) return;

    final userId = await _authService.getCurrentUserId();
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка: пользователь не авторизован'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    final celebrity = getCelebrityById(selectedVoiceId!) ?? celebrityVoices.first;
    final alarmTime = celebrity.todayWakeUpDateTime;

    final alarm = Alarm(
      id: widget.alarm?.id ?? '',
      time: alarmTime,
      label: labelController.text.isEmpty ? celebrity.name : labelController.text,
      isEnabled: widget.alarm?.isEnabled ?? true,
      repeatDays: selectedDays.toList()..sort(),
      voiceId: selectedVoiceId!,
      audioVariantId: selectedAudioVariantId,
      volume: volume.toInt(),
      userId: userId,
    );

    try {
      if (widget.alarm != null) {
        final updates = {
          'time': '${alarm.time.hour.toString().padLeft(2, '0')}:${alarm.time.minute.toString().padLeft(2, '0')}:00',
          'label': alarm.label,
          'repeat_days': alarm.repeatDays,
          'voice_id': alarm.voiceId,
          'volume': alarm.volume,
        };

        if (alarm.audioVariantId != null) {
          updates['audio_variant_id'] = alarm.audioVariantId!;
        }

        await ref.read(alarmsProvider.notifier).updateAlarm(alarm.id, updates);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Будильник обновлён'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        await ref.read(alarmsProvider.notifier).createAlarm(alarm);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Будильник создан'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getStepTitle()),
        leading: IconButton(
          icon: Icon(_currentStep > 0 ? Icons.arrow_back : Icons.close),
          onPressed: _currentStep > 0 ? _previousStep : () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          _buildStepIndicator(),

          // Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                setState(() => _currentStep = index);
              },
              children: [
                _buildCelebritySelectionStep(),
                _buildAudioTrackSelectionStep(),
                _buildSettingsStep(),
              ],
            ),
          ),

          // Bottom navigation
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Выбор знаменитости';
      case 1:
        return 'Выбор аудиодорожки';
      case 2:
        return 'Настройки';
      default:
        return '';
    }
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isActive
                          ? AppTheme.primaryColor
                          : AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (index < 2) const SizedBox(width: 8),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCelebritySelectionStep() {
    final groupedVoices = <String, List<CelebrityVoice>>{};
    for (var voice in celebrityVoices) {
      groupedVoices.putIfAbsent(voice.category, () => []).add(voice);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: groupedVoices.entries.expand((entry) {
        final items = <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Text(
              entry.key,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.secondaryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ];

        items.addAll(
          entry.value.map((voice) {
            final isSelected = voice.id == selectedVoiceId;
            return _buildCelebrityCard(voice, isSelected);
          }),
        );

        items.add(const SizedBox(height: 8));
        return items;
      }).toList(),
    );
  }

  Widget _buildCelebrityCard(CelebrityVoice voice, bool isSelected) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: isSelected ? 8 : 2,
      child: InkWell(
        onTap: () {
          setState(() {
            selectedVoiceId = voice.id;
            // Reset audio variant when changing celebrity
            selectedAudioVariantId = null;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: AppTheme.primaryColor, width: 2)
                : null,
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CelebrityAvatar(
                imageUrl: voice.imageUrl,
                name: voice.name,
                size: 80,
                showShimmer: false,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voice.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      voice.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Встаёт в ${voice.wakeUpTime}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.successColor,
                  size: 32,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAudioTrackSelectionStep() {
    if (selectedVoiceId == null) {
      return const Center(
        child: Text('Сначала выберите знаменитость'),
      );
    }

    final celebrity = getCelebrityById(selectedVoiceId!)!;
    final freeTracksCount = celebrity.audioVariants.where((v) => !v.isPremium).length;
    final premiumTracksCount = celebrity.audioVariants.where((v) => v.isPremium).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Selected celebrity info
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CelebrityAvatar(
                  imageUrl: celebrity.imageUrl,
                  name: celebrity.name,
                  size: 60,
                  showShimmer: false,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        celebrity.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Встаёт в ${celebrity.wakeUpTime}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Audio track selection
        Text(
          'Выберите аудиодорожку',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Вы можете выбрать одну из доступных аудиодорожек или пропустить этот шаг',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 16),

        // Default option
        _buildAudioTrackOption(
          title: 'По умолчанию',
          subtitle: 'Стандартная аудиодорожка',
          isPremium: false,
          isSelected: selectedAudioVariantId == null,
          onTap: () {
            setState(() {
              selectedAudioVariantId = null;
            });
          },
        ),

        const SizedBox(height: 16),
        Text(
          'Доступные варианты ($freeTracksCount бесплатных, $premiumTracksCount премиум)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),

        // Audio variants
        ...celebrity.audioVariants.map((variant) {
          return _buildAudioTrackOption(
            title: variant.title,
            subtitle: variant.isPremium ? 'Премиум аудиодорожка' : 'Бесплатная аудиодорожка',
            isPremium: variant.isPremium,
            isSelected: selectedAudioVariantId == variant.id,
            isLocked: variant.isPremium && !_hasPremium,
            onTap: () {
              if (variant.isPremium && !_hasPremium) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Эта аудиодорожка доступна только для подписчиков'),
                    backgroundColor: AppTheme.warningColor,
                  ),
                );
                return;
              }
              setState(() {
                selectedAudioVariantId = variant.id;
              });
            },
          );
        }),
      ],
    );
  }

  Widget _buildAudioTrackOption({
    required String title,
    required String subtitle,
    required bool isPremium,
    required bool isSelected,
    bool isLocked = false,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: AppTheme.primaryColor, width: 2)
                : null,
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isLocked
                      ? AppTheme.textSecondary.withOpacity(0.2)
                      : AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isLocked ? Icons.lock : Icons.audiotrack,
                  color: isLocked ? AppTheme.textSecondary : AppTheme.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (isPremium)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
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
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.successColor,
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsStep() {
    if (selectedVoiceId == null) {
      return const Center(
        child: Text('Сначала выберите знаменитость'),
      );
    }

    final celebrity = getCelebrityById(selectedVoiceId!)!;
    const dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Selected celebrity summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CelebrityAvatar(
                  imageUrl: celebrity.imageUrl,
                  name: celebrity.name,
                  size: 80,
                  showShimmer: false,
                ),
                const SizedBox(height: 12),
                Text(
                  celebrity.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.alarm,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Встаёт в ${celebrity.wakeUpTime}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Label
        TextField(
          controller: labelController,
          decoration: InputDecoration(
            labelText: 'Встаем с ${celebrity.name}',
            hintText: 'Введите название (опционально)',
            prefixIcon: const Icon(Icons.label_outline),
          ),
        ),
        const SizedBox(height: 24),

        // Repeat days
        Text(
          'Повтор',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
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

        // Volume
        Text(
          'Громкость: ${volume.toInt()}%',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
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
    );
  }

  Widget _buildBottomNavigation() {
    final canProceed = _canProceedFromCurrentStep();
    final isLastStep = _currentStep == 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppTheme.primaryColor),
                  ),
                  child: const Text('Назад'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: canProceed
                    ? (isLastStep ? _saveAlarm : _nextStep)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  disabledBackgroundColor: AppTheme.surfaceColor,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isLastStep ? 'Сохранить' : 'Далее',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
