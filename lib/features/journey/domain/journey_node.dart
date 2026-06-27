class JourneyNode {
  final String id; // e.g. "day_1", "day_4"
  final int day;
  final String title;
  final String templateType; // "swipe_deck", "cognitive_trap", "simulator"
  final Map<String, dynamic> payload; // Dynamic payload for templates

  const JourneyNode({
    required this.id,
    required this.day,
    required this.title,
    required this.templateType,
    required this.payload,
  });

  factory JourneyNode.fromJson(Map<String, dynamic> json) {
    return JourneyNode(
      id: json['id'] as String,
      day: json['day'] as int,
      title: json['title'] as String,
      templateType: json['template_type'] as String,
      payload: json['payload'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'day': day,
      'title': title,
      'template_type': templateType,
      'payload': payload,
    };
  }

  // A hardcoded list of nodes for V1 to drive the UI until a backend is needed.
  static final List<JourneyNode> defaults = [
    JourneyNode(
      id: 'day_1',
      day: 1,
      title: 'Neurons That Fire Together',
      templateType: 'swipe_deck',
      payload: const {
        'cards': [
          'Every time you give in to an urge, you strengthen the neural pathway that connects the trigger to the behavior.',
          'But the opposite is also true. Every time you experience an urge and choose NOT to act on it, you weaken that pathway.',
          'Over time, your brain physically rewires itself. The urges become less frequent and less powerful.',
        ],
      },
    ),
    JourneyNode(
      id: 'day_2',
      day: 2,
      title: 'The Dopamine Deficit',
      templateType: 'simulator',
      payload: const {
        'action': 'tap_rapidly',
        'decay_rate': 0.8,
        'lesson_text': 'Notice how the colors faded? That is what supernormal stimuli does to your dopamine receptors over time. It takes more and more to feel anything at all.',
      },
    ),
    JourneyNode(
      id: 'day_3',
      day: 3,
      title: 'System 1 vs System 2',
      templateType: 'cognitive_trap',
      payload: const {
        'question': 'When an urge hits, which system in your brain is shouting the loudest?',
        'options': [
          {'text': 'The Prefrontal Cortex (Logic)', 'is_correct': false},
          {'text': 'The Amygdala (Emotion/Survival)', 'is_correct': true},
          {'text': 'The Motor Cortex (Movement)', 'is_correct': false},
        ],
        'explanation': 'Your survival brain (System 1) thinks it NEEDS this to survive. By pausing, you allow your logical brain (System 2) to step in and realize there is no actual danger.',
      },
    ),
    JourneyNode(
      id: 'day_4',
      day: 4,
      title: 'The Coolidge Effect',
      templateType: 'swipe_deck',
      payload: const {
        'cards': [
          'Our brains evolved to seek out novelty to ensure genetic diversity.',
          'In the modern world, endless scrolling hijacks this primal mechanism.',
          'When you feel the urge for "something new," it is your brain seeking a cheap dopamine hit through an evolutionary loophole. Recognizing this breaks the loop.',
        ],
      },
    ),
    JourneyNode(
      id: 'day_5',
      day: 5,
      title: 'Transmutation',
      templateType: 'swipe_deck',
      payload: const {
        'cards': [
          'The energy you feel when an urge hits is incredibly powerful. It is the raw force of creation.',
          'Instead of suppressing it or giving in to it, harness it.',
          'Channel that intense energy into a workout, a creative project, or learning a new skill. You are not losing something; you are unlocking your potential.',
        ],
      },
    ),
  ];
}
