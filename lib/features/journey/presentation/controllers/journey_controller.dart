import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/journey/data/journey_repository.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';

class JourneyState {
  final List<String> completedNodeIds;
  final DateTime? startDate;
  final int elapsedDays;

  JourneyState({
    required this.completedNodeIds,
    required this.startDate,
    required this.elapsedDays,
  });

  bool isNodeUnlocked(int requiredDay) {
    if (elapsedDays == -1) return false;
    return elapsedDays >= (requiredDay - 1);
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
    
    final startDate = repository.getJourneyStartDate();
    int elapsedDays = -1;
    if (startDate != null) {
      elapsedDays = DateTime.now().difference(startDate).inDays;
    }

    return JourneyState(
      completedNodeIds: repository.getCompletedNodeIds(),
      startDate: startDate,
      elapsedDays: elapsedDays,
    );
  }

  Future<void> startJourney() async {
    final repository = ref.read(journeyRepositoryProvider);
    if (repository.getJourneyStartDate() == null) {
      final now = DateTime.now();
      await repository.saveJourneyStartDate(now);
      state = JourneyState(
        completedNodeIds: state.completedNodeIds,
        startDate: now,
        elapsedDays: 0,
      );
    }
  }

  Future<void> debugSetJourneyStartDate(DateTime date) async {
    final repository = ref.read(journeyRepositoryProvider);
    await repository.saveJourneyStartDate(date);
    state = JourneyState(
      completedNodeIds: state.completedNodeIds,
      startDate: date,
      elapsedDays: DateTime.now().difference(date).inDays,
    );
  }

  Future<void> markNodeAsCompleted(String nodeId) async {
    final repository = ref.read(journeyRepositoryProvider);
    await repository.saveCompletedNodeId(nodeId);
    
    state = JourneyState(
      completedNodeIds: repository.getCompletedNodeIds(),
      startDate: state.startDate,
      elapsedDays: state.elapsedDays,
    );
  }
}
