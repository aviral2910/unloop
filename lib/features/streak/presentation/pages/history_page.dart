import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/streak/domain/soul_badge.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'package:unloop/core/constants/app_constants.dart';

class _StreakPeriod {
  final DateTime start;
  final DateTime end;
  final List<String> reasons;
  final DateTime createdAt;

  _StreakPeriod({required this.start, required this.end, this.reasons = const [], required this.createdAt});

  bool get canDelete => DateTime.now().difference(createdAt).inDays <= AppConstants.maxDeletableDays;

  Duration get duration => end.difference(start);

  String get formattedDuration {
    if (duration.inDays > 0) return '${duration.inDays} ${duration.inDays == 1 ? 'day' : 'days'}';
    if (duration.inHours > 0) return '${duration.inHours} ${duration.inHours == 1 ? 'hr' : 'hrs'}';
    if (duration.inMinutes > 0) return '${duration.inMinutes} ${duration.inMinutes == 1 ? 'min' : 'mins'}';
    return '${duration.inSeconds} s';
  }
}

class HistoryPage extends HookConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(streakControllerProvider);
    final history = state.history;

    // Parse all periods
    final List<_StreakPeriod> allPeriods = [];
    for (int i = 0; i < history.length - 1; i++) {
      final start = history[i].timestamp;
      final instance = history[i + 1];
      allPeriods.add(_StreakPeriod(
        start: start, 
        end: instance.timestamp, 
        reasons: instance.reasons, 
        createdAt: instance.createdAt
      ));
    }
    
    // Reverse so most recent is first
    allPeriods.sort((a, b) => b.end.compareTo(a.end));

    // Find min and max months
    DateTime minDate = DateTime.now();
    DateTime maxDate = DateTime.now();
    if (allPeriods.isNotEmpty) {
      maxDate = allPeriods.first.end; // Most recent
      minDate = allPeriods.last.end;  // Oldest
    }

    final currentMonth = useState(DateTime(maxDate.year, maxDate.month));

    // Filter periods for the selected month
    final currentPeriods = allPeriods.where((p) {
      return p.end.year == currentMonth.value.year && p.end.month == currentMonth.value.month;
    }).toList();

    void nextMonth() {
      final next = DateTime(currentMonth.value.year, currentMonth.value.month + 1);
      if (next.isBefore(DateTime(maxDate.year, maxDate.month + 1))) {
        currentMonth.value = next;
      }
    }

    void prevMonth() {
      final prev = DateTime(currentMonth.value.year, currentMonth.value.month - 1);
      if (prev.isAfter(DateTime(minDate.year, minDate.month - 1))) {
        currentMonth.value = prev;
      }
    }

    final canGoNext = currentMonth.value.isBefore(DateTime(maxDate.year, maxDate.month));
    final canGoPrev = currentMonth.value.isAfter(DateTime(minDate.year, minDate.month));

    return Scaffold(
      appBar: AppBar(
        title: const Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Month Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: canGoPrev ? prevMonth : null,
                    color: canGoPrev ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                  ),
                  Text(
                    DateFormat.yMMMM().format(currentMonth.value),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: canGoNext ? nextMonth : null,
                    color: canGoNext ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                  ),
                ],
              ),
            ),
            const Divider(),
            
            // List of periods
            Expanded(
              child: currentPeriods.isEmpty
                  ? Center(
                      child: Text(
                        'No breaks logged this month.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: currentPeriods.length,
                      itemBuilder: (context, index) {
                        final period = currentPeriods[index];
                        final earnedBadges = SoulBadge.all
                            .where((b) => period.duration.inDays >= b.requiredDays)
                            .toList();
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16.0),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        DateFormat.MMMd().add_jm().format(period.end),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        'Started: ${DateFormat.MMMd().add_jm().format(period.start)}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      period.formattedDuration,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              children: [
                                if (period.reasons.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'REASON',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.2,
                                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        if (period.reasons.length == 1)
                                          Text(
                                            BreakReason.getTitleById(period.reasons.first),
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Theme.of(context).colorScheme.onSurface,
                                            ),
                                          )
                                        else
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: period.reasons.map((r) {
                                              return Padding(
                                                padding: const EdgeInsets.only(bottom: 4),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '• ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Theme.of(context).colorScheme.onSurface,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        BreakReason.getTitleById(r),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          color: Theme.of(context).colorScheme.onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (earnedBadges.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: earnedBadges.map((badge) {
                                        final primaryColor = Theme.of(context).colorScheme.primary;
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: primaryColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(badge.icon, size: 14, color: primaryColor),
                                              const SizedBox(width: 4),
                                              Text(
                                                badge.name,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Logged at: ${DateFormat.yMMMd().add_jm().format(period.createdAt)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                                    ),
                                  ),
                                ),
                                if (period.canDelete) ...[
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        ref.read(streakControllerProvider.notifier).removeHistoryItem(period.end);
                                      },
                                      icon: const Icon(Icons.delete_outline, size: 16),
                                      label: const Text('Delete Record'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Theme.of(context).colorScheme.error,
                                        side: BorderSide(
                                          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
