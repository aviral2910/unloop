import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unloop/features/streak/domain/streak_instance.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final streakRepositoryProvider = Provider<StreakRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StreakRepository(prefs);
});

class StreakRepository {
  final SharedPreferences _prefs;
  static const _instancesKey = 'streak_instances_list';
  static const _targetKey = 'streak_target_days';

  StreakRepository(this._prefs);

  List<StreakInstance> getInstances() {
    final jsonString = _prefs.getString(_instancesKey);
    if (jsonString != null) {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((e) => StreakInstance.fromJson(e as Map<String, dynamic>)).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    }
    return [];
  }

  Future<void> saveInstances(List<StreakInstance> instances) async {
    final List<Map<String, dynamic>> mapList = instances.map((e) => e.toJson()).toList();
    await _prefs.setString(_instancesKey, jsonEncode(mapList));
  }

  Future<void> addInstance(StreakInstance instance) async {
    final instances = getInstances();
    instances.add(instance);
    await saveInstances(instances);
  }

  Future<void> removeInstance(DateTime time) async {
    final instances = getInstances();
    instances.removeWhere((e) => e.timestamp.millisecondsSinceEpoch == time.millisecondsSinceEpoch);
    await saveInstances(instances);
  }

  Future<void> wipeHistory() async {
    // Clear old legacy keys just in case
    await _prefs.remove('streak_history_list');
    await _prefs.remove('break_reasons_map');
    await _prefs.remove('break_created_at_map');

    await _prefs.remove(_instancesKey);
    // automatically seed with now so the app doesn't break
    final now = DateTime.now();
    await addInstance(StreakInstance(timestamp: now, createdAt: now));
  }

  int getTargetDays() {
    return _prefs.getInt(_targetKey) ?? 7; // Default 7 days
  }

  Future<void> setTargetDays(int days) async {
    await _prefs.setInt(_targetKey, days);
  }
}
