import 'trigger.dart';
import 'action.dart';

/// Represents a custom IF-THEN rule
/// IF [triggers] are met AND [conditions] are true THEN perform [actions]
class Rule {
  final String id;
  final String name;
  final String? description;
  final List<Trigger> triggers;
  final List<RuleCondition> conditions;
  final List<BlinkAction> actions;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime? lastTriggeredAt;

  const Rule({
    required this.id,
    required this.name,
    this.description,
    required this.triggers,
    this.conditions = const [],
    required this.actions,
    this.isEnabled = true,
    required this.createdAt,
    this.lastTriggeredAt,
  });

  Rule copyWith({
    String? id,
    String? name,
    String? description,
    List<Trigger>? triggers,
    List<RuleCondition>? conditions,
    List<BlinkAction>? actions,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? lastTriggeredAt,
  }) {
    return Rule(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      triggers: triggers ?? this.triggers,
      conditions: conditions ?? this.conditions,
      actions: actions ?? this.actions,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'triggers': triggers.map((t) => t.toJson()).toList(),
      'conditions': conditions.map((c) => c.toJson()).toList(),
      'actions': actions.map((a) => a.toJson()).toList(),
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'lastTriggeredAt': lastTriggeredAt?.toIso8601String(),
    };
  }

  factory Rule.fromJson(Map<String, dynamic> json) {
    return Rule(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      triggers: (json['triggers'] as List)
          .map((t) => Trigger.fromJson(t as Map<String, dynamic>))
          .toList(),
      conditions:
          (json['conditions'] as List?)
              ?.map((c) => RuleCondition.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      actions: (json['actions'] as List)
          .map((a) => BlinkAction.fromJson(a as Map<String, dynamic>))
          .toList(),
      isEnabled: json['isEnabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastTriggeredAt: json['lastTriggeredAt'] != null
          ? DateTime.parse(json['lastTriggeredAt'] as String)
          : null,
    );
  }

  /// Check if this rule uses camera-based triggers
  bool get requiresCamera => triggers.any((t) => t.type.requiresCamera);

  /// Get a summary of the rule for display
  String get summary {
    final triggerNames = triggers.map((t) => t.type.displayName).join(' or ');
    final actionNames = actions.map((a) => a.type.displayName).join(', ');
    return 'IF $triggerNames THEN $actionNames';
  }
}

/// Condition types for rules
enum ConditionType {
  /// Only during specified time range
  timeRange,

  /// Only when device is charging
  isCharging,

  /// Only when connected to specific WiFi
  wifiConnected,

  /// Only on specific days
  specificDays,
}

extension ConditionTypeExtension on ConditionType {
  String get displayName {
    switch (this) {
      case ConditionType.timeRange:
        return 'During Time';
      case ConditionType.isCharging:
        return 'When Charging';
      case ConditionType.wifiConnected:
        return 'On WiFi';
      case ConditionType.specificDays:
        return 'On Days';
    }
  }

  String get description {
    switch (this) {
      case ConditionType.timeRange:
        return 'Only active between specific hours';
      case ConditionType.isCharging:
        return 'Only active when device is charging';
      case ConditionType.wifiConnected:
        return 'Only active when connected to WiFi';
      case ConditionType.specificDays:
        return 'Only active on specific days of the week';
    }
  }
}

/// Represents a condition that must be met for a rule to trigger
class RuleCondition {
  final ConditionType type;
  final Map<String, dynamic> parameters;
  final bool isEnabled;

  const RuleCondition({
    required this.type,
    this.parameters = const {},
    this.isEnabled = true,
  });

  RuleCondition copyWith({
    ConditionType? type,
    Map<String, dynamic>? parameters,
    bool? isEnabled,
  }) {
    return RuleCondition(
      type: type ?? this.type,
      parameters: parameters ?? this.parameters,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.index,
      'parameters': parameters,
      'isEnabled': isEnabled,
    };
  }

  factory RuleCondition.fromJson(Map<String, dynamic> json) {
    return RuleCondition(
      type: ConditionType.values[json['type'] as int],
      parameters: Map<String, dynamic>.from(json['parameters'] ?? {}),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  /// Create a time range condition
  factory RuleCondition.timeRange({
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) {
    return RuleCondition(
      type: ConditionType.timeRange,
      parameters: {
        'startHour': startHour,
        'startMinute': startMinute,
        'endHour': endHour,
        'endMinute': endMinute,
      },
    );
  }

  /// Create a charging condition
  factory RuleCondition.charging() {
    return const RuleCondition(type: ConditionType.isCharging);
  }

  /// Get display text for this condition
  String get displayText {
    switch (type) {
      case ConditionType.timeRange:
        final startHour = parameters['startHour'] ?? 0;
        final startMinute = parameters['startMinute'] ?? 0;
        final endHour = parameters['endHour'] ?? 0;
        final endMinute = parameters['endMinute'] ?? 0;
        return '${_formatTime(startHour, startMinute)} - ${_formatTime(endHour, endMinute)}';
      case ConditionType.isCharging:
        return 'While charging';
      case ConditionType.wifiConnected:
        return 'On WiFi';
      case ConditionType.specificDays:
        return 'Specific days';
    }
  }

  String _formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
