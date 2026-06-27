import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/journey/data/journey_repository.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';

class JourneyState {
  final List<String> completedNodeIds;
  final int currentStreakDays;

  JourneyState({
    required this.completedNodeIds,
    required this.currentStreakDays,
  });

  bool isNodeUnlocked(int requiredDay) {
    return currentStreakDays >= requiredDay;
  }

  bool isNodeCompleted(String nodeId) {
    return completedNodeIds.contains(nodeId);
  }

  JourneyNode? getNextPendingNode() {
    // Find the first node that is unlocked but NOT completed.
    for (final node in JourneyNode.defaults) {
      if (isNodeUnlocked(node.day) && !isNodeCompleted(node.id)) {
        return node;
      }
    }
    return null; // All unlocked nodes are completed, or no nodes unlocked
  }
}

final journeyControllerProvider = NotifierProvider<JourneyController, JourneyState>(JourneyController.new);

class JourneyController extends Notifier<JourneyState> {
  @override
  JourneyState build() {
    final repository = ref.watch(journeyRepositoryProvider);
    final streakState = ref.watch(streakControllerProvider);
    
    int currentStreakDays = 0;
    if (streakState.history.isNotEmpty) {
      final startTime = streakState.history.last.timestamp;
      currentStreakDays = DateTime.now().difference(startTime).inDays;
    }

    return JourneyState(
      completedNodeIds: repository.getCompletedNodeIds(),
      currentStreakDays: currentStreakDays,
    );
  }

  Future<void> markNodeAsCompleted(String nodeId) async {
    final repository = ref.read(journeyRepositoryProvider);
    await repository.saveCompletedNodeId(nodeId);
    
    // Trigger a rebuild by getting the updated list
    state = JourneyState(
      completedNodeIds: repository.getCompletedNodeIds(),
      currentStreakDays: state.currentStreakDays,
    );
  }
}
