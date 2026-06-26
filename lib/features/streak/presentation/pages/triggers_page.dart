import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:intl/intl.dart';

class TriggersPage extends HookConsumerWidget {
  const TriggersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final history = streakState.history;
    
    // 0 = All, 1 = Monday ... 7 = Sunday
    final selectedDay = useState<int>(0);

    if (history.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Fall Triggers'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(child: Text('No falls recorded yet.')),
      );
    }

    // 1. Group by Reason ID, filtering by selectedDay if it's not 0
    final Map<String, int> reasonCounts = {};
    final Map<String, List<Map<String, dynamic>>> reasonOccurrences = {};

    for (int i = 0; i < history.length; i++) {
      final instance = history[i];
      
      // Filter by day of week if a specific day is selected
      if (selectedDay.value != 0 && instance.timestamp.weekday != selectedDay.value) {
        continue;
      }
      
      // Calculate streak length before this break
      DateTime previousDate;
      if (i > 0) {
        previousDate = history[i - 1].timestamp;
      } else {
        // If it's the first break, use createdAt
        previousDate = instance.createdAt;
      }
      
      final streakDays = instance.timestamp.difference(previousDate).inDays;

      for (final reason in instance.reasons) {
        reasonCounts[reason] = (reasonCounts[reason] ?? 0) + 1;
        if (!reasonOccurrences.containsKey(reason)) {
          reasonOccurrences[reason] = [];
        }
        reasonOccurrences[reason]!.add({
          'date': instance.timestamp,
          'streakDays': streakDays,
        });
      }
    }

    final sortedReasons = reasonCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final daysOfWeek = [
      {'label': 'All', 'value': 0},
      {'label': 'Mon', 'value': DateTime.monday},
      {'label': 'Tue', 'value': DateTime.tuesday},
      {'label': 'Wed', 'value': DateTime.wednesday},
      {'label': 'Thu', 'value': DateTime.thursday},
      {'label': 'Fri', 'value': DateTime.friday},
      {'label': 'Sat', 'value': DateTime.saturday},
      {'label': 'Sun', 'value': DateTime.sunday},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fall Triggers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            height: 50,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: daysOfWeek.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = daysOfWeek[index];
                final isSelected = selectedDay.value == day['value'];
                
                return ChoiceChip(
                  label: Text(
                    day['label'] as String,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      selectedDay.value = day['value'] as int;
                    }
                  },
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected 
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                        : Colors.transparent,
                    ),
                  ),
                  elevation: 0,
                  pressElevation: 0,
                  showCheckmark: false,
                );
              },
            ),
          ),
          
          // Triggers List
          Expanded(
            child: sortedReasons.isEmpty 
              ? Center(
                  child: Text(
                    'No triggers found for this day.',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  itemCount: sortedReasons.length,
                  itemBuilder: (context, index) {
                    final reasonId = sortedReasons[index].key;
                    final count = sortedReasons[index].value;
                    
                    final breakReason = BreakReason.all.firstWhere(
                      (r) => r.id == reasonId, 
                      orElse: () => BreakReason(id: reasonId, title: reasonId, description: 'Custom reason.'),
                    );

                    final occurrences = reasonOccurrences[reasonId] ?? [];
                    occurrences.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));

                    return _TriggerCard(
                      key: ValueKey('${reasonId}_${selectedDay.value}'),
                      breakReason: breakReason,
                      count: count,
                      occurrences: occurrences,
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

class _TriggerCard extends HookWidget {
  final BreakReason breakReason;
  final int count;
  final List<Map<String, dynamic>> occurrences;

  const _TriggerCard({
    super.key,
    required this.breakReason,
    required this.count,
    required this.occurrences,
  });

  @override
  Widget build(BuildContext context) {
    final isExpanded = useState(false);
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');

    return GestureDetector(
      onTap: () => isExpanded.value = !isExpanded.value,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24.0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        breakReason.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        breakReason.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Icon(
                      isExpanded.value ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: isExpanded.value
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Container(
                          height: 1,
                          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'OCCURRENCES',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...occurrences.map((occurrence) {
                          final date = occurrence['date'] as DateTime;
                          final streakDays = occurrence['streakDays'] as int;
                          final streakText = streakDays == 1 ? '1 day' : '$streakDays days';
                          
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    dateFormat.format(date),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Broke after $streakText',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
