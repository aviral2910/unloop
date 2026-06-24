class SoulBadge {
  final String id;
  final String name;
  final String description;
  final int requiredDays;

  const SoulBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredDays,
  });

  static const List<SoulBadge> all = [
    SoulBadge(
      id: 'spark',
      name: 'Spark',
      description: 'The first flicker of intention.',
      requiredDays: 1,
    ),
    SoulBadge(
      id: 'ember',
      name: 'Ember',
      description: 'A growing warmth of dedication.',
      requiredDays: 3,
    ),
    SoulBadge(
      id: 'awakened',
      name: 'Awakened',
      description: 'Your awareness expands.',
      requiredDays: 7,
    ),
    SoulBadge(
      id: 'resonant',
      name: 'Resonant',
      description: 'Finding harmony in the process.',
      requiredDays: 14,
    ),
    SoulBadge(
      id: 'ethereal',
      name: 'Ethereal',
      description: 'Rising above the mundane.',
      requiredDays: 30,
    ),
    SoulBadge(
      id: 'transcendent',
      name: 'Transcendent',
      description: 'Moving beyond old limitations.',
      requiredDays: 90,
    ),
    SoulBadge(
      id: 'enlightened',
      name: 'Enlightened',
      description: 'A deep understanding of the self.',
      requiredDays: 180,
    ),
    SoulBadge(
      id: 'ascended',
      name: 'Ascended',
      description: 'A master of your own domain.',
      requiredDays: 365,
    ),
  ];
}
