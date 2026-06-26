import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final streakRepositoryProvider = Provider<StreakRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StreakRepository(prefs);
});

class StreakRepository {
  final SharedPreferences _prefs;
  static const _storageKey = 'streak_instances_list';
  static const _targetKey = 'streak_target_days';

  StreakRepository(this._prefs);

  List<BreakInstance> getInstances() {
    final data = _prefs.getString(_storageKey);
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      return decoded.map((e) => BreakInstance.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  Future<void> saveInstances(List<BreakInstance> instances) async {
    final encoded = jsonEncode(instances.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
  }

  Future<void> addInstance(BreakInstance instance) async {
    final instances = getInstances();
    instances.add(instance);
    instances.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    await saveInstances(instances);
  }

  Future<void> removeInstance(DateTime timestamp) async {
    final instances = getInstances();
    instances.removeWhere((element) => element.timestamp.isAtSameMomentAs(timestamp));
    await saveInstances(instances);
  }

  Future<void> wipeHistory() async {
    // Clear old legacy keys just in case
    await _prefs.remove('streak_history_list');
    await _prefs.remove('break_reasons_map');
    await _prefs.remove('break_created_at_map');

    await _prefs.remove(_storageKey);
    // automatically seed with now so the app doesn't break
    final now = DateTime.now();
    await addInstance(BreakInstance(timestamp: now, createdAt: now));
  }

  int getTargetDays() {
    return _prefs.getInt(_targetKey) ?? 7; // Default 7 days
  }

  Future<void> setTargetDays(int days) async {
    await _prefs.setInt(_targetKey, days);
  }
}
