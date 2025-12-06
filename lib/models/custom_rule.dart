class CustomRule {
  final String id;
  String name;
  String trigger;
  List<String> triggers;
  String action;
  int thresholdSeconds;
  bool isEnabled;
  String? alarmUri;
  String? alarmTitle;

  CustomRule({
    required this.id,
    required this.name,
    required this.trigger,
    List<String>? triggers,
    required this.action,
    required this.thresholdSeconds,
    this.isEnabled = true,
    this.alarmUri,
    this.alarmTitle,
  }) : triggers = triggers ?? [trigger];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'trigger': trigger,
    'triggers': triggers,
    'action': action,
    'thresholdSeconds': thresholdSeconds,
    'isEnabled': isEnabled,
    'alarmUri': alarmUri,
    'alarmTitle': alarmTitle,
  };

  factory CustomRule.fromJson(Map<String, dynamic> json) {
    final trigger = json['trigger'] as String;
    final triggers =
        (json['triggers'] as List<dynamic>?)?.cast<String>() ?? [trigger];
    return CustomRule(
      id: json['id'],
      name: json['name'],
      trigger: trigger,
      triggers: triggers,
      action: json['action'],
      thresholdSeconds: json['thresholdSeconds'],
      isEnabled: json['isEnabled'] ?? true,
      alarmUri: json['alarmUri'],
      alarmTitle: json['alarmTitle'],
    );
  }
}
