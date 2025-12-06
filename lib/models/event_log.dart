import 'action.dart';
import 'trigger.dart';

/// Types of events that can be logged
enum EventLogType {
  /// BlinkLock was turned on
  guardEnabled,

  /// BlinkLock was turned off
  guardDisabled,

  /// A trigger was detected
  triggerDetected,

  /// An action was executed
  actionExecuted,

  /// An error occurred
  error,

  /// Mode was changed
  modeChanged,
}

extension EventLogTypeExtension on EventLogType {
  String get displayName {
    switch (this) {
      case EventLogType.guardEnabled:
        return 'Guard Enabled';
      case EventLogType.guardDisabled:
        return 'Guard Disabled';
      case EventLogType.triggerDetected:
        return 'Trigger Detected';
      case EventLogType.actionExecuted:
        return 'Action Executed';
      case EventLogType.error:
        return 'Error';
      case EventLogType.modeChanged:
        return 'Mode Changed';
    }
  }
}

/// Represents a logged event for analytics
class EventLog {
  final String id;
  final EventLogType type;
  final DateTime timestamp;
  final String? description;
  final TriggerType? triggerType;
  final ActionType? actionType;
  final String? modeId;
  final Map<String, dynamic>? metadata;

  const EventLog({
    required this.id,
    required this.type,
    required this.timestamp,
    this.description,
    this.triggerType,
    this.actionType,
    this.modeId,
    this.metadata,
  });

  EventLog copyWith({
    String? id,
    EventLogType? type,
    DateTime? timestamp,
    String? description,
    TriggerType? triggerType,
    ActionType? actionType,
    String? modeId,
    Map<String, dynamic>? metadata,
  }) {
    return EventLog(
      id: id ?? this.id,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      description: description ?? this.description,
      triggerType: triggerType ?? this.triggerType,
      actionType: actionType ?? this.actionType,
      modeId: modeId ?? this.modeId,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
      'triggerType': triggerType?.index,
      'actionType': actionType?.index,
      'modeId': modeId,
      'metadata': metadata,
    };
  }

  factory EventLog.fromJson(Map<String, dynamic> json) {
    return EventLog(
      id: json['id'] as String,
      type: EventLogType.values[json['type'] as int],
      timestamp: DateTime.parse(json['timestamp'] as String),
      description: json['description'] as String?,
      triggerType: json['triggerType'] != null
          ? TriggerType.values[json['triggerType'] as int]
          : null,
      actionType: json['actionType'] != null
          ? ActionType.values[json['actionType'] as int]
          : null,
      modeId: json['modeId'] as String?,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  /// Create an event for guard enabled
  factory EventLog.guardEnabled({String? modeId}) {
    return EventLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: EventLogType.guardEnabled,
      timestamp: DateTime.now(),
      description: 'BlinkLock protection enabled',
      modeId: modeId,
    );
  }

  /// Create an event for guard disabled
  factory EventLog.guardDisabled() {
    return EventLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: EventLogType.guardDisabled,
      timestamp: DateTime.now(),
      description: 'BlinkLock protection disabled',
    );
  }

  /// Create an event for trigger detected
  factory EventLog.triggerDetected(TriggerType trigger, {String? modeId}) {
    return EventLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: EventLogType.triggerDetected,
      timestamp: DateTime.now(),
      description: '${trigger.displayName} detected',
      triggerType: trigger,
      modeId: modeId,
    );
  }

  /// Create an event for action executed
  factory EventLog.actionExecuted(ActionType action, {String? triggeredBy}) {
    return EventLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: EventLogType.actionExecuted,
      timestamp: DateTime.now(),
      description: '${action.displayName} executed',
      actionType: action,
      metadata: triggeredBy != null ? {'triggeredBy': triggeredBy} : null,
    );
  }

  /// Get the time formatted for display
  String get formattedTime {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Get the date formatted for display
  String get formattedDate {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[timestamp.month - 1]} ${timestamp.day}';
  }
}

/// Analytics summary data
class AnalyticsSummary {
  final int totalAutoLocks;
  final int totalAlarms;
  final int totalTriggers;
  final Duration averageSleepDetectionTime;
  final Map<TriggerType, int> triggerCounts;
  final Map<ActionType, int> actionCounts;
  final List<HourlyActivity> hourlyActivity;

  const AnalyticsSummary({
    required this.totalAutoLocks,
    required this.totalAlarms,
    required this.totalTriggers,
    required this.averageSleepDetectionTime,
    required this.triggerCounts,
    required this.actionCounts,
    required this.hourlyActivity,
  });

  factory AnalyticsSummary.empty() {
    return const AnalyticsSummary(
      totalAutoLocks: 0,
      totalAlarms: 0,
      totalTriggers: 0,
      averageSleepDetectionTime: Duration.zero,
      triggerCounts: {},
      actionCounts: {},
      hourlyActivity: [],
    );
  }
}

/// Represents activity for a specific hour
class HourlyActivity {
  final int hour;
  final int triggerCount;
  final int actionCount;

  const HourlyActivity({
    required this.hour,
    required this.triggerCount,
    required this.actionCount,
  });
}
