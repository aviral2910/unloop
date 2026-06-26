import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';

class BreakLoopPage extends HookConsumerWidget {
  const BreakLoopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final isPastTime = useState(false);
    final selectedDate = useState<DateTime?>(null);
    final selectedTime = useState<TimeOfDay?>(null);
    final reasonController = useTextEditingController();

    // Track selected reason IDs
    final selectedReasonIds = useState<Set<String>>({});
    final showAllReasons = useState(false);

    void submit() {
      final notifier = ref.read(streakControllerProvider.notifier);

      // Combine IDs and custom notes
      final reasons = selectedReasonIds.value.toList();
      final customText = reasonController.text.trim();

      if (customText.isNotEmpty) {
        reasons.add(customText);
      }

      if (!isPastTime.value) {
        notifier.resetStreak(reasons: reasons);
      } else {
        final now = DateTime.now();
        final date = selectedDate.value ?? now;
        final time = selectedTime.value ?? TimeOfDay.fromDateTime(now);
        final breakDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        if (breakDateTime.isAfter(now)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cannot log a break in the future.')),
          );
          return;
        }
        notifier.logPastBreak(breakDateTime, reasons: reasons);
      }
      Navigator.of(context).pop();
    }

    // Compute frequencies
    final history = streakState.history;
    final Map<String, int> frequencies = {};
    for (final instance in history) {
      for (final r in instance.reasons) {
        frequencies[r] = (frequencies[r] ?? 0) + 1;
      }
    }

    final sortedReasons = List<BreakReason>.from(BreakReason.all);
    sortedReasons.sort((a, b) {
      if (a.id == 'other') return 1;
      if (b.id == 'other') return -1;
      
      final aFreq = frequencies[a.id] ?? 0;
      final bFreq = frequencies[b.id] ?? 0;
      
      if (aFreq != bFreq) return bFreq.compareTo(aFreq);
      return a.title.compareTo(b.title);
    });

    // Determine which reasons to show
    final displayReasons = showAllReasons.value
        ? sortedReasons
        : sortedReasons.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Log Break',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segmented Control
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        title: 'Just Now',
                        isSelected: !isPastTime.value,
                        onTap: () => isPastTime.value = false,
                      ),
                    ),
                    Expanded(
                      child: _SegmentButton(
                        title: 'Past Time',
                        isSelected: isPastTime.value,
                        onTap: () {
                          isPastTime.value = true;
                          if (selectedDate.value == null) {
                            selectedDate.value = DateTime.now();
                            selectedTime.value = TimeOfDay.now();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              if (isPastTime.value) ...[
                Text(
                  'When did this happen?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final now = DateTime.now();
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate.value ?? now,
                            firstDate: DateTime(2000),
                            lastDate: now,
                          );
                          if (date != null) {
                            selectedDate.value = date;
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.3),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 20,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                selectedDate.value != null
                                    ? DateFormat.yMMMd().format(
                                        selectedDate.value!,
                                      )
                                    : 'Select Date',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: selectedTime.value ?? TimeOfDay.now(),
                          );
                          if (time != null) {
                            selectedTime.value = time;
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.3),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 20,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                selectedTime.value != null
                                    ? selectedTime.value!.format(context)
                                    : 'Select Time',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Why did this happen?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 12,
                        children: [
                          ...displayReasons.map((reason) {
                            final isSelected = selectedReasonIds.value.contains(
                              reason.id,
                            );
                            return FilterChip(
                              label: Text(reason.title),
                              selected: isSelected,
                              onSelected: (selected) {
                                final newSet = Set<String>.from(
                                  selectedReasonIds.value,
                                );
                                if (selected) {
                                  newSet.add(reason.id);
                                } else {
                                  newSet.remove(reason.id);
                                }
                                selectedReasonIds.value = newSet;
                              },
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.3),
                              selectedColor: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.2),
                              checkmarkColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.onSurface
                                          .withValues(alpha: 0.8),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                            .withValues(alpha: 0.5)
                                      : Theme.of(context).colorScheme.outline
                                            .withValues(alpha: 0.1),
                                ),
                              ),
                            );
                          }),

                          if (!showAllReasons.value)
                            ActionChip(
                              label: const Text('View All'),
                              avatar: const Icon(Icons.expand_more, size: 16),
                              onPressed: () => showAllReasons.value = true,
                              backgroundColor: Colors.transparent,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.secondary
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                          if (showAllReasons.value)
                            ActionChip(
                              label: const Text('Show Less'),
                              avatar: const Icon(Icons.expand_less, size: 16),
                              onPressed: () => showAllReasons.value = false,
                              backgroundColor: Colors.transparent,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.secondary
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: reasonController,
                        maxLines: 4,
                        minLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Add a custom reason (optional)....',
                          hintStyle: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.2),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.2),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.5),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              ElevatedButton(
                onPressed: submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isPastTime.value ? 'LOG PAST BREAK' : 'BREAK LOOP NOW',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}
