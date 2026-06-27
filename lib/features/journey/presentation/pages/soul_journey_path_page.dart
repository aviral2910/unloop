import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';
import 'package:unloop/features/journey/presentation/widgets/templates/swipe_deck_template.dart';
import 'package:unloop/features/journey/presentation/widgets/templates/cognitive_trap_template.dart';
import 'package:unloop/features/journey/presentation/widgets/templates/simulator_template.dart';

class SoulJourneyPathPage extends HookConsumerWidget {
  const SoulJourneyPathPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journeyState = ref.watch(journeyControllerProvider);
    final nodes = JourneyNode.defaults;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Soul Journey', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        itemCount: nodes.length,
        itemBuilder: (context, index) {
          final node = nodes[index];
          final isUnlocked = journeyState.isNodeUnlocked(node.day);
          final isCompleted = journeyState.isNodeCompleted(node.id);

          return _JourneyNodeWidget(
            node: node,
            isUnlocked: isUnlocked,
            isCompleted: isCompleted,
            isLast: index == nodes.length - 1,
            onTap: () {
              if (isUnlocked) {
                Widget destination;
                switch (node.templateType) {
                  case 'swipe_deck':
                    destination = SwipeDeckTemplate(node: node);
                    break;
                  case 'cognitive_trap':
                    destination = CognitiveTrapTemplate(node: node);
                    break;
                  case 'simulator':
                    destination = SimulatorTemplate(node: node);
                    break;
                  default:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Unknown template type: ${node.templateType}')),
                    );
                    return;
                }
                
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => destination),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Unlocks on Day ${node.day} of your current streak.')),
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _JourneyNodeWidget extends StatelessWidget {
  final JourneyNode node;
  final bool isUnlocked;
  final bool isCompleted;
  final bool isLast;
  final VoidCallback onTap;

  const _JourneyNodeWidget({
    required this.node,
    required this.isUnlocked,
    required this.isCompleted,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    Color dotColor = colorScheme.outline.withValues(alpha: 0.3);
    Color textColor = colorScheme.onSurface.withValues(alpha: 0.5);
    IconData? icon;

    if (isCompleted) {
      dotColor = colorScheme.primary;
      textColor = colorScheme.primary;
      icon = Icons.check;
    } else if (isUnlocked) {
      dotColor = colorScheme.secondary;
      textColor = colorScheme.onSurface;
      icon = Icons.play_arrow;
    } else {
      icon = Icons.lock;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Line & Dot
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked ? dotColor.withValues(alpha: 0.2) : Colors.transparent,
                  border: Border.all(color: dotColor, width: 2),
                ),
                child: Icon(icon, size: 16, color: dotColor),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: dotColor.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Content Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isUnlocked 
                        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isUnlocked
                          ? colorScheme.outline.withValues(alpha: 0.2)
                          : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Day ${node.day}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        node.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
                          color: isUnlocked ? colorScheme.onSurface : textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
