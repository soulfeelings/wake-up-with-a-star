import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';

class WakeUpTimeChart extends StatelessWidget {
  final List<WakeUpRecord> records;

  const WakeUpTimeChart({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Недостаточно данных для отображения графика',
            style: TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Берём последние 7 записей
    final recentRecords = records.take(7).toList().reversed.toList();

    return Container(
      padding: const EdgeInsets.all(16),
      height: 250,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: AppTheme.surfaceColor,
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < recentRecords.length) {
                    final record = recentRecords[value.toInt()];
                    final day = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'][record.date.weekday - 1];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 60,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  final hour = (value ~/ 60).toInt();
                  final minute = (value % 60).toInt();
                  return Text(
                    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: false,
          ),
          minX: 0,
          maxX: (recentRecords.length - 1).toDouble(),
          minY: _getMinY(recentRecords),
          maxY: _getMaxY(recentRecords),
          lineBarsData: [
            // Запланированное время
            LineChartBarData(
              spots: recentRecords.asMap().entries.map((entry) {
                final index = entry.key;
                final record = entry.value;
                final minutes = record.alarmTime.hour * 60 + record.alarmTime.minute;
                return FlSpot(index.toDouble(), minutes.toDouble());
              }).toList(),
              isCurved: true,
              color: AppTheme.secondaryColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.secondaryColor,
                    strokeWidth: 2,
                    strokeColor: AppTheme.backgroundColor,
                  );
                },
              ),
              belowBarData: BarAreaData(show: false),
            ),
            // Реальное время пробуждения
            LineChartBarData(
              spots: recentRecords.asMap().entries.map((entry) {
                final index = entry.key;
                final record = entry.value;
                final minutes = record.wakeUpTime.hour * 60 + record.wakeUpTime.minute;
                return FlSpot(index.toDouble(), minutes.toDouble());
              }).toList(),
              isCurved: true,
              color: AppTheme.primaryColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final record = recentRecords[index];
                  return FlDotCirclePainter(
                    radius: 4,
                    color: record.onTime ? AppTheme.successColor : AppTheme.errorColor,
                    strokeWidth: 2,
                    strokeColor: AppTheme.backgroundColor,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primaryColor.withOpacity(0.1),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  final record = recentRecords[barSpot.x.toInt()];
                  final hour = (barSpot.y ~/ 60).toInt();
                  final minute = (barSpot.y % 60).toInt();
                  return LineTooltipItem(
                    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  double _getMinY(List<WakeUpRecord> records) {
    final allMinutes = records.expand((r) => [
      r.alarmTime.hour * 60 + r.alarmTime.minute,
      r.wakeUpTime.hour * 60 + r.wakeUpTime.minute,
    ]);
    return (allMinutes.reduce((a, b) => a < b ? a : b) - 30).toDouble();
  }

  double _getMaxY(List<WakeUpRecord> records) {
    final allMinutes = records.expand((r) => [
      r.alarmTime.hour * 60 + r.alarmTime.minute,
      r.wakeUpTime.hour * 60 + r.wakeUpTime.minute,
    ]);
    return (allMinutes.reduce((a, b) => a > b ? a : b) + 30).toDouble();
  }
}

class SuccessRateChart extends StatelessWidget {
  final double successRate;

  const SuccessRateChart({
    super.key,
    required this.successRate,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 60,
          sections: [
            PieChartSectionData(
              color: AppTheme.successColor,
              value: successRate,
              title: '${successRate.toStringAsFixed(1)}%',
              radius: 40,
              titleStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            PieChartSectionData(
              color: AppTheme.errorColor.withOpacity(0.3),
              value: 100 - successRate,
              title: '',
              radius: 35,
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklyHeatmap extends StatelessWidget {
  final List<WakeUpRecord> records;

  const WeeklyHeatmap({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    // Группируем записи по дням недели
    final Map<int, List<WakeUpRecord>> recordsByDay = {};
    for (var record in records) {
      final day = record.date.weekday - 1; // 0 = Monday
      recordsByDay.putIfAbsent(day, () => []).add(record);
    }

    const dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Активность по дням недели',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(7, (index) {
              final dayRecords = recordsByDay[index] ?? [];
              final successCount = dayRecords.where((r) => r.onTime).length;
              final totalCount = dayRecords.length;
              final intensity = totalCount > 0 ? successCount / totalCount : 0.0;

              return Column(
                children: [
                  Text(
                    dayNames[index],
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: intensity > 0
                          ? AppTheme.successColor.withOpacity(0.2 + intensity * 0.8)
                          : AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        totalCount.toString(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: intensity > 0.5 ? Colors.white : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
