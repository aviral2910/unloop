import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unloop/features/streak/data/streak_repository.dart'; // To get sharedPreferencesProvider

final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return JourneyRepository(prefs);
});

class JourneyRepository {
  final SharedPreferences _prefs;
  static const _completedNodesKey = 'completed_journey_nodes';

  JourneyRepository(this._prefs);

  List<String> getCompletedNodeIds() {
    final data = _prefs.getStringList(_completedNodesKey);
    if (data != null) {
      return data;
    }
    return [];
  }

  Future<void> saveCompletedNodeId(String nodeId) async {
    final completed = getCompletedNodeIds();
    if (!completed.contains(nodeId)) {
      completed.add(nodeId);
      await _prefs.setStringList(_completedNodesKey, completed);
    }
  }

  Future<void> wipeJourneyData() async {
    await _prefs.remove(_completedNodesKey);
  }
}
