import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'package:unloop/features/streak/presentation/pages/triggers_page.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';

class StatsPage extends HookConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final history = streakState.history;

    if (history.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 1. Compute Journey Metrics
    final now = DateTime.now();
    List<Map<String, dynamic>> journeyData = [];

    for (int i = 0; i < history.length; i++) {
      final start = history[i].timestamp;
      final end = (i == history.length - 1) ? now : history[i + 1].timestamp;
      final durationDays = end.difference(start).inDays;
      journeyData.add({'start': start, 'days': durationDays});
    }

    final currentJourneyDays = journeyData.isNotEmpty
        ? journeyData.last['days'] as int
        : 0;
    final totalJourneys = journeyData.length;

    int longestJourneyDays = 0;
    int totalCleanDays = 0;

    for (final data in journeyData) {
      final days = data['days'] as int;
      if (days > longestJourneyDays) longestJourneyDays = days;
      totalCleanDays += days;
    }

    final avgJourneyDays = totalJourneys > 0
        ? (totalCleanDays / totalJourneys).round()
        : 0;

    // 2. Compute Reason Metrics
    final Map<String, int> reasonCounts = {};
    for (int i = 1; i < history.length; i++) {
      for (final reason in history[i].reasons) {
        reasonCounts[reason] = (reasonCounts[reason] ?? 0) + 1;
      }
    }

    final sortedReasons = reasonCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 3. Compute Day-wise Metrics
    final List<int> dayCounts = List.filled(7, 0);
    for (int i = 1; i < history.length; i++) {
      dayCounts[history[i].timestamp.weekday - 1]++;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR INSIGHTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 24),
          _buildHeroCard(context, currentJourneyDays, longestJourneyDays),
          const SizedBox(height: 16),
          _buildStatGrid(
            context,
            totalCleanDays,
            avgJourneyDays,
            totalJourneys,
          ),
          if (history.length > 1) ...[
            const SizedBox(height: 32),
            Text(
              'FALLS BY DAY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 24),
            _buildDaywisePieChart(context, dayCounts),
          ],
          if (journeyData.length > 1) ...[
            const SizedBox(height: 32),
            Text(
              'JOURNEY HISTORY',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 24),
            _buildJourneyChart(context, journeyData),
          ],
          if (sortedReasons.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text(
              'FALL TRIGGERS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 24),
            _buildReasonStats(context, sortedReasons.take(5).toList()),
            if (sortedReasons.length > 5) ...[
              const SizedBox(height: 16),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TriggersPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.list, size: 16),
                  label: const Text('VIEW ALL TRIGGERS'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ],
          const SizedBox(height: 120), // Bottom padding
          const SizedBox(height: 120), // Bottom padding
        ].animate(interval: 100.ms).fadeIn(delay: 300.ms, duration: 600.ms, curve: Curves.easeOutCubic).slideY(delay: 300.ms, begin: 0.1, end: 0, curve: Curves.easeOutCubic),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, int current, int longest) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Journey',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$current',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w200,
                      height: 1.0,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'DAYS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Personal Best',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$longest Days',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid(
    BuildContext context,
    int totalClean,
    int avgJourney,
    int totalJourneys,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildSmallStatCard(
            context,
            'Total Clean',
            '$totalClean',
            'DAYS',
            Icons.wb_sunny_outlined,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSmallStatCard(
            context,
            'Avg Length',
            '$avgJourney',
            'DAYS',
            Icons.balance,
          ),
        ),
      ],
    );
  }

  Widget _buildSmallStatCard(
    BuildContext context,
    String title,
    String value,
    String unit,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.05),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w300,
                  height: 1.0,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyChart(
    BuildContext context,
    List<Map<String, dynamic>> journeyData,
  ) {
    // Only show last 7 journeys for clarity so dates fit
    final displayData = journeyData.length > 7
        ? journeyData.sublist(journeyData.length - 7)
        : journeyData;

    if (displayData.isEmpty) return const SizedBox();

    final maxY =
        displayData.map((e) => e['days'] as int).reduce(max).toDouble() + 5;

    return Container(
      height: 200,
      padding: const EdgeInsets.only(top: 24, right: 24, left: 12, bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.05),
        ),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.05),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= displayData.length || index < 0)
                    return const SizedBox();
                  final date = displayData[index]['start'] as DateTime;

                  final monthStr = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec',
                  ][date.month - 1];
                  final displayStr = '$monthStr\n${date.day}';

                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      displayStr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.secondary.withValues(alpha: 0.5),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (displayData.length - 1).toDouble().clamp(1.0, double.infinity),
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(displayData.length, (index) {
                return FlSpot(
                  index.toDouble(),
                  (displayData[index]['days'] as int).toDouble(),
                );
              }),
              isCurved: true,
              curveSmoothness: 0.3,
              color: Theme.of(context).colorScheme.primary,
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
                gradient: LinearGradient(
                  colors: [
                    Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.3),
                    Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonStats(
    BuildContext context,
    List<MapEntry<String, int>> sortedReasons,
  ) {
    if (sortedReasons.isEmpty) return const SizedBox();

    int maxCount = sortedReasons.first.value;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: sortedReasons.map((entry) {
          final title = BreakReason.getTitleById(entry.key);
          final count = entry.value;
          final percentage = maxCount > 0
              ? (count / maxCount).clamp(0.0, 1.0)
              : 0.0;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        height: 16.8, // Matches text height (12 * 1.4)
                        alignment: Alignment.center,
                        child: Stack(
                          alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: percentage,
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Theme.of(context).colorScheme.primary
                                        .withValues(alpha: 0.3),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        count == 1 ? '1 TIME' : '$count TIMES',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDaywisePieChart(BuildContext context, List<int> dayCounts) {
    final labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final baseColor = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    
    final List<Color> sectionColors = [
      baseColor,
      baseColor.withValues(alpha: 0.85),
      baseColor.withValues(alpha: 0.7),
      baseColor.withValues(alpha: 0.55),
      baseColor.withValues(alpha: 0.4),
      baseColor.withValues(alpha: 0.25),
      baseColor.withValues(alpha: 0.1),
    ];

    int total = dayCounts.fold(0, (a, b) => a + b);

    final List<Map<String, dynamic>> sortedDays = [];
    for (int i = 0; i < 7; i++) {
      if (dayCounts[i] > 0) {
        sortedDays.add({
          'label': labels[i],
          'count': dayCounts[i],
        });
      }
    }
    sortedDays.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    return Container(
      height: 240,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: List.generate(sortedDays.length, (i) {
                  final data = sortedDays[i];
                  final value = (data['count'] as int).toDouble();
                  return PieChartSectionData(
                    value: value,
                    color: sectionColors[i % sectionColors.length],
                    title: '${((value / total) * 100).round()}%',
                    radius: 20,
                    titlePositionPercentageOffset: 1.6,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF878681), // Titanium color
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(sortedDays.length, (i) {
                final data = sortedDays[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: sectionColors[i % sectionColors.length],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        data['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${data['count']}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: onSurface,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
