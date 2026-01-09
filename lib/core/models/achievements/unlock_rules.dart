/// Unlock rules model
class UnlockRules {
  final String type;
  final String? metric;
  final String? comparison;
  final int? value;
  final String? operator;
  final List<Map<String, dynamic>>? conditions;

  const UnlockRules({
    required this.type,
    this.metric,
    this.comparison,
    this.value,
    this.operator,
    this.conditions,
  });

  factory UnlockRules.fromJson(Map<String, dynamic> json) {
    return UnlockRules(
      type: json['type'] as String,
      metric: json['metric'] as String?,
      comparison: json['comparison'] as String?,
      value: json['value'] as int?,
      operator: json['operator'] as String?,
      conditions: (json['conditions'] as List?)?.cast<Map<String, dynamic>>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (metric != null) 'metric': metric,
      if (comparison != null) 'comparison': comparison,
      if (value != null) 'value': value,
      if (operator != null) 'operator': operator,
      if (conditions != null) 'conditions': conditions,
    };
  }

  /// Rule types
  static const String count = 'count';
  static const String cumulative = 'cumulative';
  static const String streak = 'streak';
  static const String timeBased = 'time_based';
  static const String composite = 'composite';
}
