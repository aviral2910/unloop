import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';

class StatsPage extends HookConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final history = streakState.history;

    // The first item in history is the start of the journey, not a loop break.
    // So we only count items from index 1 onwards as actual 'breaks'.
    final breaksHistory = history.length > 1 ? history.sublist(1).map((e) => e.timestamp).toList() : <DateTime>[];

    return SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Loop Breaks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fewer breaks mean a stronger soul.',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 16),
            _buildSummaryCards(context, breaksHistory),
            const SizedBox(height: 48),
            Text(
              'Breaks in Last 7 Days',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            _buildWeeklyChart(context, breaksHistory),
            const SizedBox(height: 48),
            Text(
              'Monthly Breakdown (Breaks)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            _buildMonthlyChart(context, breaksHistory),
            const SizedBox(height: 32),
          ],
        ),
      );
  }

  Widget _buildSummaryCards(BuildContext context, List<DateTime> history) {
    final now = DateTime.now();
    final todayCount = history.where((dt) => dt.year == now.year && dt.month == now.month && dt.day == now.day).length;
    final weekCount = history.where((dt) => dt.isAfter(now.subtract(const Duration(days: 7)))).length;
    final totalCount = history.length;

    return Row(
      children: [
        Expanded(child: _buildSummaryCard(context, 'Today', todayCount.toString())),
        const SizedBox(width: 16),
        Expanded(child: _buildSummaryCard(context, '7 Days', weekCount.toString())),
        const SizedBox(width: 16),
        Expanded(child: _buildSummaryCard(context, 'Total', totalCount.toString())),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(BuildContext context, List<DateTime> history) {
    final now = DateTime.now();
    final List<int> counts = List.filled(7, 0);
    
    for (var dt in history) {
      final diff = now.difference(dt).inDays;
      if (diff < 7 && diff >= 0) {
        // 0 is today, 6 is 6 days ago. We map 0 to index 6.
        counts[6 - diff]++;
      }
    }

    final maxY = counts.isEmpty ? 5.0 : (counts.reduce((a, b) => a > b ? a : b) + 2).toDouble();

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final date = now.subtract(Duration(days: 6 - value.toInt()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      DateFormat('E').format(date).substring(0, 1),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: counts[index].toDouble(),
                  color: index == 6 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5),
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMonthlyChart(BuildContext context, List<DateTime> history) {
    final now = DateTime.now();
    final List<int> counts = List.filled(6, 0); // Last 6 months
    
    for (var dt in history) {
      final monthDiff = (now.year - dt.year) * 12 + now.month - dt.month;
      if (monthDiff < 6 && monthDiff >= 0) {
        counts[5 - monthDiff]++;
      }
    }

    final maxY = counts.isEmpty ? 10.0 : (counts.reduce((a, b) => a > b ? a : b) + 5).toDouble();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final date = DateTime(now.year, now.month - (5 - value.toInt()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      DateFormat('MMM').format(date),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 5,
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(6, (index) {
                return FlSpot(index.toDouble(), counts[index].toDouble());
              }),
              isCurved: true,
              color: Theme.of(context).colorScheme.secondary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: Theme.of(context).colorScheme.surface,
                    strokeWidth: 2,
                    strokeColor: Theme.of(context).colorScheme.primary,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
