import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

class DiagonalTimePicker extends StatefulWidget {
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const DiagonalTimePicker({
    super.key,
    required this.initialTime,
    required this.onTimeChanged,
  });

  @override
  State<DiagonalTimePicker> createState() => _DiagonalTimePickerState();
}

class _DiagonalTimePickerState extends State<DiagonalTimePicker> {
  late int selectedHour;
  late int selectedMinute;
  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialTime.hour;
    selectedMinute = widget.initialTime.minute;

    hourController = FixedExtentScrollController(initialItem: selectedHour);
    minuteController = FixedExtentScrollController(initialItem: selectedMinute);
  }

  @override
  void dispose() {
    hourController.dispose();
    minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          // Диагональный разделитель (фон)
          CustomPaint(
            size: const Size(double.infinity, 280),
            painter: DiagonalDividerPainter(),
          ),
          // Два столбца со скроллерами
          Row(
            children: [
              // Часы (левый столбец)
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: hourController,
                  itemExtent: 50,
                  physics: const FixedExtentScrollPhysics(),
                  diameterRatio: 1.5,
                  perspective: 0.003,
                  squeeze: 1.0,
                  onSelectedItemChanged: (index) {
                    setState(() {
                      selectedHour = index;
                    });
                    widget.onTimeChanged(
                      TimeOfDay(hour: selectedHour, minute: selectedMinute),
                    );
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (context, index) {
                      if (index < 0 || index >= 24) return null;

                      final isSelected = index == selectedHour;
                      final distance = (index - selectedHour).abs();
                      final opacity = math.max(0.15, 1.0 - (distance * 0.3));

                      return Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 30),
                        child: Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: isSelected ? 48 : 36,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
                            color: isSelected
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary.withOpacity(opacity),
                            height: 1.2,
                          ),
                        ),
                      );
                    },
                    childCount: 24,
                  ),
                ),
              ),
              // Минуты (правый столбец)
              Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: minuteController,
                  itemExtent: 50,
                  physics: const FixedExtentScrollPhysics(),
                  diameterRatio: 1.5,
                  perspective: 0.003,
                  squeeze: 1.0,
                  onSelectedItemChanged: (index) {
                    setState(() {
                      selectedMinute = index;
                    });
                    widget.onTimeChanged(
                      TimeOfDay(hour: selectedHour, minute: selectedMinute),
                    );
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (context, index) {
                      if (index < 0 || index >= 60) return null;

                      final isSelected = index == selectedMinute;
                      final distance = (index - selectedMinute).abs();
                      final opacity = math.max(0.15, 1.0 - (distance * 0.3));

                      return Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 30),
                        child: Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            fontSize: isSelected ? 48 : 36,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
                            color: isSelected
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary.withOpacity(opacity),
                            height: 1.2,
                          ),
                        ),
                      );
                    },
                    childCount: 60,
                  ),
                ),
              ),
            ],
          ),
          // Верхний градиент
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 60,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.cardColor,
                      AppTheme.cardColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Нижний градиент
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 60,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppTheme.cardColor,
                      AppTheme.cardColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DiagonalDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Параметры волн
    final centerX = size.width / 2;
    const waveWidth = 25.0;
    const waveAmplitude = 12.0;
    const numberOfWaves = 7;
    final waveHeight = size.height / numberOfWaves;

    // Рисуем только контур волн без заливки
    final borderPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Левая волна
    final leftWavePath = Path();
    leftWavePath.moveTo(centerX - waveWidth, 0);

    for (int i = 0; i <= numberOfWaves; i++) {
      final y = i * waveHeight;
      final nextY = (i + 1) * waveHeight;

      if (i < numberOfWaves) {
        leftWavePath.quadraticBezierTo(
          centerX - waveWidth - waveAmplitude,
          y + waveHeight * 0.25,
          centerX - waveWidth,
          y + waveHeight * 0.5,
        );
        leftWavePath.quadraticBezierTo(
          centerX - waveWidth + waveAmplitude,
          y + waveHeight * 0.75,
          centerX - waveWidth,
          nextY,
        );
      }
    }
    canvas.drawPath(leftWavePath, borderPaint);

    // Правая волна
    final rightWavePath = Path();
    rightWavePath.moveTo(centerX + waveWidth, 0);

    for (int i = 0; i <= numberOfWaves; i++) {
      final y = i * waveHeight;
      final nextY = (i + 1) * waveHeight;

      if (i < numberOfWaves) {
        rightWavePath.quadraticBezierTo(
          centerX + waveWidth + waveAmplitude,
          y + waveHeight * 0.25,
          centerX + waveWidth,
          y + waveHeight * 0.5,
        );
        rightWavePath.quadraticBezierTo(
          centerX + waveWidth - waveAmplitude,
          y + waveHeight * 0.75,
          centerX + waveWidth,
          nextY,
        );
      }
    }
    canvas.drawPath(rightWavePath, borderPaint);
  }

  @override
  bool shouldRepaint(DiagonalDividerPainter oldDelegate) => false;
}
