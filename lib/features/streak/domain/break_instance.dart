class BreakReason {
  final String id;
  final String title;
  final String description;

  const BreakReason({
    required this.id,
    required this.title,
    required this.description,
  });

  static const List<BreakReason> all = [
    BreakReason(id: 'stressed_anxious', title: 'Stressed or Anxious', description: 'I feel overwhelmed and need an escape to numb my mind.'),
    BreakReason(id: 'bored_understimulated', title: 'Bored & Under-stimulated', description: 'I have empty time and my brain is craving cheap novelty.'),
    BreakReason(id: 'tired_exhausted', title: 'Tired or Exhausted', description: 'My willpower is low, I just want a quick hit to fall asleep.'),
    BreakReason(id: 'lonely_disconnected', title: 'Lonely or Disconnected', description: 'I feel isolated and am seeking a substitute for real intimacy.'),
    BreakReason(id: 'procrastination', title: 'Procrastination', description: 'I am avoiding a difficult task and looking for an excuse.'),
    BreakReason(id: 'social_app', title: 'Social App Stimulation', description: 'I saw something suggestive while scrolling that sparked the urge.'),
    BreakReason(id: 'sad_down', title: 'Sad or Feeling Down', description: 'I had a bad day and want an artificial boost to my mood.'),
    BreakReason(id: 'angry_frustrated', title: 'Angry or Frustrated', description: 'Things aren\'t going my way and I want to blow off steam.'),
    BreakReason(id: 'autopilot', title: 'Autopilot Habit', description: 'I don\'t even have a strong urge, it\'s just muscle memory right now.'),
    BreakReason(id: 'physical_urge', title: 'Just a Physical Urge', description: 'I feel fine emotionally, this is just a random biological spike.'),
    BreakReason(id: 'other', title: 'Other reason', description: 'Custom reason.'),
  ];
  
  static String getTitleById(String id) {
    try {
      return all.firstWhere((reason) => reason.id == id).title;
    } catch (e) {
      return id; // If not found, return the ID itself (handles custom strings perfectly)
    }
  }
}

class BreakInstance {
  final DateTime timestamp;
  final DateTime createdAt;
  final List<String> reasons; // List of IDs OR custom string

  BreakInstance({
    required this.timestamp,
    required this.createdAt,
    this.reasons = const [],
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.millisecondsSinceEpoch,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'reasons': reasons,
  };

  factory BreakInstance.fromJson(Map<String, dynamic> json) {
    List<String> reasonsList = [];
    if (json['reasons'] != null) {
      reasonsList = List<String>.from(json['reasons']);
    } else if (json['reason'] != null) {
      // Migrate old data
      reasonsList = [json['reason'] as String];
    }
    
    return BreakInstance(
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      reasons: reasonsList,
    );
  }
}
