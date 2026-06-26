import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/streak/data/streak_repository.dart';
import 'package:unloop/features/streak/domain/soul_badge.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'dart:math' as math;

class StreakState {
  final List<BreakInstance> history;
  final Map<String, int> badgeCounts;

  StreakState({
    required this.history,
    required this.badgeCounts,
  });

  StreakState copyWith({
    List<BreakInstance>? history,
    Map<String, int>? badgeCounts,
  }) {
    return StreakState(
      history: history ?? this.history,
      badgeCounts: badgeCounts ?? this.badgeCounts,
    );
  }

  SoulBadge get nextTargetBadge {
    if (history.isEmpty) return SoulBadge.all.first;
    
    final startTime = history.last.timestamp;
    final currentStreakDays = DateTime.now().difference(startTime).inDays;
    
    // Find the first badge that requires more days than we currently have
    for (var badge in SoulBadge.all) {
      if (currentStreakDays < badge.requiredDays) {
        return badge;
      }
    }
    
    // If all unlocked, return the last one
    return SoulBadge.all.last;
  }
}

final streakControllerProvider = NotifierProvider<StreakController, StreakState>(StreakController.new);

class StreakController extends Notifier<StreakState> {
  Map<String, int> _computeBadgeCounts(List<BreakInstance> history) {
    final Map<String, int> counts = {};
    for (var badge in SoulBadge.all) {
      counts[badge.id] = 0;
    }
    
    if (history.isEmpty) return counts;

    final now = DateTime.now();

    // Past streaks
    for (int i = 0; i < history.length - 1; i++) {
      final start = history[i].timestamp;
      final end = history[i + 1].timestamp;
      final days = end.difference(start).inDays;
      for (var badge in SoulBadge.all) {
        if (days >= badge.requiredDays) {
          counts[badge.id] = (counts[badge.id] ?? 0) + 1;
        }
      }
    }

    // Current streak
    final start = history.last.timestamp;
    final currentDays = now.difference(start).inDays;
    for (var badge in SoulBadge.all) {
      if (currentDays >= badge.requiredDays) {
        counts[badge.id] = (counts[badge.id] ?? 0) + 1;
      }
    }

    return counts;
  }

  @override
  StreakState build() {
    final repository = ref.watch(streakRepositoryProvider);
    final history = repository.getInstances();
    
    if (history.isEmpty) {
      return StreakState(
        history: [],
        badgeCounts: _computeBadgeCounts([]),
      );
    }
    
    return StreakState(
      history: history,
      badgeCounts: _computeBadgeCounts(history),
    );
  }

  Future<void> logBreak(List<String> reasons) async {
    final now = DateTime.now();
    await ref.read(streakRepositoryProvider).addInstance(BreakInstance(timestamp: now, createdAt: now, reasons: reasons));
    state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> resetStreak({List<String> reasons = const []}) async {
    final now = DateTime.now();
    await ref.read(streakRepositoryProvider).addInstance(BreakInstance(timestamp: now, createdAt: now, reasons: reasons));
    state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> logPastBreak(DateTime date, {List<String> reasons = const []}) async {
    await ref.read(streakRepositoryProvider).addInstance(BreakInstance(timestamp: date, createdAt: DateTime.now(), reasons: reasons));
    state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> removeHistoryItem(DateTime time) async {
    await ref.read(streakRepositoryProvider).removeInstance(time);
    state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
    await checkAndUnlockSouls();
  }

  // --- UAT Helpers ---
  Future<void> wipeAllData() async {
    await ref.read(streakRepositoryProvider).wipeHistory();
    state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> startJourney(List<String> selectedReasons) async {
    final repo = ref.read(streakRepositoryProvider);
    final now = DateTime.now();
    final initialInstance = BreakInstance(
      timestamp: now,
      createdAt: now,
      reasons: selectedReasons,
    );
    await repo.saveInstances([initialInstance]);
    state = state.copyWith(history: repo.getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> injectDates(List<DateTime> dates, {DateTime? createdAt}) async {
    final repo = ref.read(streakRepositoryProvider);
    final currentHistory = repo.getInstances();
    for (var date in dates) {
      currentHistory.add(BreakInstance(
        timestamp: date, 
        createdAt: createdAt ?? date,
      ));
    }
    currentHistory.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    await repo.saveInstances(currentHistory);
    state = state.copyWith(history: repo.getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> injectRandomData(int months, int maxReasonsPerDay) async {
    final repo = ref.read(streakRepositoryProvider);
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: months * 30));
    
    await repo.wipeHistory();
    List<BreakInstance> newHistory = [];
    newHistory.add(BreakInstance(timestamp: startDate, createdAt: startDate));
    
    final random = math.Random();
    DateTime currentDate = startDate;
    
    while (currentDate.isBefore(now)) {
      currentDate = currentDate.add(const Duration(days: 1));
      
      // ~15% chance of falling on a given day
      if (random.nextDouble() < 0.15) {
        final fallTime = DateTime(
          currentDate.year,
          currentDate.month,
          currentDate.day,
          random.nextInt(24),
          random.nextInt(60),
        );
        
        if (fallTime.isAfter(now)) continue;
        
        int numReasons = random.nextInt(maxReasonsPerDay) + 1;
        List<BreakReason> availableReasons = List.from(BreakReason.all);
        availableReasons.removeWhere((r) => r.id == 'other');
        availableReasons.shuffle();
        
        List<String> selectedReasons = availableReasons.take(numReasons).map((r) => r.id).toList();
        
        newHistory.add(BreakInstance(
          timestamp: fallTime,
          createdAt: fallTime,
          reasons: selectedReasons,
        ));
      }
    }
    
    newHistory.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    await repo.saveInstances(newHistory);
    state = state.copyWith(history: repo.getInstances());
    await checkAndUnlockSouls();
  }

  Future<void> setCurrentStreakStartDate(DateTime date) async {
    final currentHistory = List<BreakInstance>.from(state.history);
    if (currentHistory.isNotEmpty) {
      final old = currentHistory.last;
      currentHistory[currentHistory.length - 1] = BreakInstance(
        timestamp: date,
        createdAt: old.createdAt,
        reasons: old.reasons,
      );
      currentHistory.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      await ref.read(streakRepositoryProvider).saveInstances(currentHistory);
      state = state.copyWith(history: ref.read(streakRepositoryProvider).getInstances());
      await checkAndUnlockSouls();
    }
  }
  // -------------------

  Future<void> checkAndUnlockSouls() async {
    state = state.copyWith(badgeCounts: _computeBadgeCounts(state.history));
  }
}
