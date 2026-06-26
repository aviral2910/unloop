import 'package:flutter/material.dart';

class SoulBadge {
  final String id;
  final String name;
  final String description;
  final int requiredDays;
  final IconData icon;

  const SoulBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredDays,
    required this.icon,
  });

  static const List<SoulBadge> all = [
    SoulBadge(
      id: 'first_breath',
      name: 'The First Breath',
      description: 'The beginning of your journey.',
      requiredDays: 1,
      icon: Icons.air,
    ),
    SoulBadge(
      id: 'quiet_mind',
      name: 'Quiet Mind',
      description: 'Finding space between the noise.',
      requiredDays: 3,
      icon: Icons.spa,
    ),
    SoulBadge(
      id: 'inner_stillness',
      name: 'Inner Stillness',
      description: 'A deep sense of peace takes root.',
      requiredDays: 7,
      icon: Icons.self_improvement,
    ),
    SoulBadge(
      id: 'clear_vision',
      name: 'Clear Vision',
      description: 'Seeing the path forward without illusion.',
      requiredDays: 14,
      icon: Icons.visibility_outlined,
    ),
    SoulBadge(
      id: 'pure_will',
      name: 'Pure Will',
      description: 'An unbreakable inner strength.',
      requiredDays: 30,
      icon: Icons.local_fire_department_outlined,
    ),
    SoulBadge(
      id: 'unbound_soul',
      name: 'Unbound Soul',
      description: 'Breaking free from old gravities.',
      requiredDays: 90,
      icon: Icons.flight,
    ),
    SoulBadge(
      id: 'deep_harmony',
      name: 'Deep Harmony',
      description: 'Perfect resonance with your true self.',
      requiredDays: 180,
      icon: Icons.all_inclusive,
    ),
    SoulBadge(
      id: 'unlooped',
      name: 'The Unlooped',
      description: 'Total freedom. Total ascension.',
      requiredDays: 365,
      icon: Icons.brightness_7,
    ),
  ];
}
