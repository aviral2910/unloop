import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/journey/data/journey_repository.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/core/providers/device_preview_provider.dart';

class UatPage extends HookConsumerWidget {
  const UatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useCurrentTimeForCreatedAt = useState(false);
    final monthsToGenerate = useState<double>(3);
    final maxReasons = useState<double>(3);

    return Scaffold(
      appBar: AppBar(title: const Text('UAT Controls')),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'Test Streak Features',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enable Device Preview'),
            subtitle: const Text(
              'Simulate other phone dimensions and test responsive UI',
            ),
            value: ref.watch(devicePreviewEnabledProvider),
            onChanged: (val) {
              ref.read(devicePreviewEnabledProvider.notifier).state = val;
            },
          ),
          const Divider(height: 32),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Use Current Time for CreatedAt'),
            subtitle: const Text(
              'If checked, injected break will be deletable (createdAt = now). If unchecked, it will be un-deletable (createdAt = break time).',
            ),
            value: useCurrentTimeForCreatedAt.value,
            onChanged: (val) => useCurrentTimeForCreatedAt.value = val ?? false,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: const Text('Inject Past Streak Period'),
            subtitle: const Text(
              'Add a start date and a break date to history',
            ),
            onTap: () async {
              final start = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 7)),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                helpText: 'SELECT START DATE',
              );
              if (start != null && context.mounted) {
                final end = await showDatePicker(
                  context: context,
                  initialDate: start.add(const Duration(days: 1)),
                  firstDate: start,
                  lastDate: DateTime.now(),
                  helpText: 'SELECT BREAK DATE',
                );
                if (end != null && context.mounted) {
                  ref.read(streakControllerProvider.notifier).injectDates(
                    [start, end],
                    createdAt: useCurrentTimeForCreatedAt.value
                        ? DateTime.now()
                        : end,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Streak period injected successfully.'),
                    ),
                  );
                }
              }
            },
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit_calendar),
            title: const Text('Set Current Streak Start'),
            subtitle: const Text('Change when your active streak started'),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                helpText: 'SELECT NEW START DATE',
              );
              if (date != null && context.mounted) {
                ref
                    .read(streakControllerProvider.notifier)
                    .setCurrentStreakStartDate(date);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Current streak start date updated.'),
                  ),
                );
              }
            },
          ),
          const Divider(height: 32),
          Text(
            'Test Soul Journey',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Journey Elapsed Days: ${ref.watch(journeyControllerProvider).elapsedDays.clamp(0, 30)}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Slider(
                  value: ref
                      .watch(journeyControllerProvider)
                      .elapsedDays
                      .clamp(0, 30)
                      .toDouble(),
                  min: 0,
                  max: 30,
                  divisions: 30,
                  label: ref
                      .watch(journeyControllerProvider)
                      .elapsedDays
                      .clamp(0, 30)
                      .toString(),
                  onChanged: (val) {
                    final targetDate = DateTime.now().subtract(
                      Duration(days: val.toInt()),
                    );
                    ref
                        .read(journeyControllerProvider.notifier)
                        .debugSetJourneyStartDate(targetDate);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.delete_forever,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'Wipe All Data',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            subtitle: const Text('Reset history to a fresh state'),
            onTap: () {
              ref.read(streakControllerProvider.notifier).wipeAllData();
              ref.read(journeyRepositoryProvider).wipeJourneyData();
              ref.invalidate(journeyControllerProvider);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('All data wiped.')));
            },
          ),
          const Divider(height: 32),
          Text(
            'Generate Random Data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Months to generate: ${monthsToGenerate.value.round()}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Slider(
                  value: monthsToGenerate.value,
                  min: 1,
                  max: 120,
                  divisions: 119,
                  label: monthsToGenerate.value.round().toString(),
                  onChanged: (val) => monthsToGenerate.value = val,
                ),
                const SizedBox(height: 8),
                Text(
                  'Max reasons per fall: ${maxReasons.value.round()}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Slider(
                  value: maxReasons.value,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: maxReasons.value.round().toString(),
                  onChanged: (val) => maxReasons.value = val,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await ref
                          .read(streakControllerProvider.notifier)
                          .injectRandomData(
                            monthsToGenerate.value.round(),
                            maxReasons.value.round(),
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Random history generated successfully!',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('GENERATE DATA'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
