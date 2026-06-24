class StreakInstance {
  final DateTime timestamp;
  final DateTime createdAt;
  final String? reason;

  StreakInstance({
    required this.timestamp,
    required this.createdAt,
    this.reason,
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.millisecondsSinceEpoch,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'reason': reason,
  };

  factory StreakInstance.fromJson(Map<String, dynamic> json) => StreakInstance(
    timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
    reason: json['reason'] as String?,
  );
}
