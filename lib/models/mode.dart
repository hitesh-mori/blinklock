import 'package:flutter/material.dart';
import 'rule.dart';
import 'trigger.dart';
import 'action.dart';

/// Predefined modes that come with the app
enum PresetModeType { sleepLock, studyAlarm, idleLock, custom }

extension PresetModeTypeExtension on PresetModeType {
  String get displayName {
    switch (this) {
      case PresetModeType.sleepLock:
        return 'Sleep Lock';
      case PresetModeType.studyAlarm:
        return 'Study Alarm';
      case PresetModeType.idleLock:
        return 'Idle Lock';
      case PresetModeType.custom:
        return 'Custom';
    }
  }

  String get description {
    switch (this) {
      case PresetModeType.sleepLock:
        return 'Locks screen when you fall asleep at night';
      case PresetModeType.studyAlarm:
        return 'Alerts you if you start dozing while studying';
      case PresetModeType.idleLock:
        return 'Locks phone when left idle to save battery';
      case PresetModeType.custom:
        return 'Your custom configuration';
    }
  }

  IconData get icon {
    switch (this) {
      case PresetModeType.sleepLock:
        return Icons.bedtime_rounded;
      case PresetModeType.studyAlarm:
        return Icons.school_rounded;
      case PresetModeType.idleLock:
        return Icons.battery_saver_rounded;
      case PresetModeType.custom:
        return Icons.tune_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case PresetModeType.sleepLock:
        return const Color(0xFF8B5CF6); // Purple
      case PresetModeType.studyAlarm:
        return const Color(0xFF10B981); // Green
      case PresetModeType.idleLock:
        return const Color(0xFFF59E0B); // Amber
      case PresetModeType.custom:
        return const Color(0xFF3B82F6); // Blue
    }
  }
}

/// Represents a mode configuration
class Mode {
  final String id;
  final String name;
  final String? description;
  final PresetModeType type;
  final List<Rule> rules;
  final bool isEnabled;
  final bool isActive;
  final TimeOfDay? activeStartTime;
  final TimeOfDay? activeEndTime;
  final IconData icon;
  final Color accentColor;

  const Mode({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.rules,
    this.isEnabled = true,
    this.isActive = false,
    this.activeStartTime,
    this.activeEndTime,
    required this.icon,
    required this.accentColor,
  });

  Mode copyWith({
    String? id,
    String? name,
    String? description,
    PresetModeType? type,
    List<Rule>? rules,
    bool? isEnabled,
    bool? isActive,
    TimeOfDay? activeStartTime,
    TimeOfDay? activeEndTime,
    IconData? icon,
    Color? accentColor,
  }) {
    return Mode(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      rules: rules ?? this.rules,
      isEnabled: isEnabled ?? this.isEnabled,
      isActive: isActive ?? this.isActive,
      activeStartTime: activeStartTime ?? this.activeStartTime,
      activeEndTime: activeEndTime ?? this.activeEndTime,
      icon: icon ?? this.icon,
      accentColor: accentColor ?? this.accentColor,
    );
  }

  /// Get the active time range as a formatted string
  String? get activeTimeRangeText {
    if (activeStartTime == null || activeEndTime == null) return null;
    return '${_formatTimeOfDay(activeStartTime!)} - ${_formatTimeOfDay(activeEndTime!)}';
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// Create the default Sleep Lock mode
  factory Mode.sleepLock() {
    return Mode(
      id: 'sleep_lock',
      name: 'Sleep Lock',
      description: 'Locks screen when you fall asleep at night',
      type: PresetModeType.sleepLock,
      rules: [
        Rule(
          id: 'sleep_lock_rule',
          name: 'Sleep Detection',
          triggers: [
            const Trigger(type: TriggerType.eyesClosed, durationSeconds: 5),
          ],
          conditions: [
            RuleCondition.timeRange(
              startHour: 22,
              startMinute: 0,
              endHour: 6,
              endMinute: 0,
            ),
          ],
          actions: [
            BlinkAction.defaultFor(ActionType.lockScreen),
            BlinkAction.defaultFor(ActionType.dimScreen),
            BlinkAction.defaultFor(ActionType.enableDnd),
          ],
          createdAt: DateTime.now(),
        ),
      ],
      isEnabled: true,
      activeStartTime: const TimeOfDay(hour: 22, minute: 0),
      activeEndTime: const TimeOfDay(hour: 6, minute: 0),
      icon: Icons.bedtime_rounded,
      accentColor: PresetModeType.sleepLock.accentColor,
    );
  }

  /// Create the default Study Alarm mode
  factory Mode.studyAlarm() {
    return Mode(
      id: 'study_alarm',
      name: 'Study Alarm',
      description: 'Alerts you if you start dozing while studying',
      type: PresetModeType.studyAlarm,
      rules: [
        Rule(
          id: 'study_alarm_rule',
          name: 'Drowsiness Alert',
          triggers: [
            const Trigger(type: TriggerType.eyesClosed, durationSeconds: 3),
          ],
          actions: [
            BlinkAction.defaultFor(ActionType.playAlarm),
            BlinkAction.defaultFor(ActionType.vibrate),
          ],
          createdAt: DateTime.now(),
        ),
      ],
      isEnabled: true,
      icon: Icons.school_rounded,
      accentColor: PresetModeType.studyAlarm.accentColor,
    );
  }

  /// Create the default Idle Lock mode
  factory Mode.idleLock() {
    return Mode(
      id: 'idle_lock',
      name: 'Idle Lock',
      description: 'Locks phone when left idle to save battery',
      type: PresetModeType.idleLock,
      rules: [
        Rule(
          id: 'idle_lock_rule',
          name: 'Idle Detection',
          triggers: [
            const Trigger(type: TriggerType.noTouch, durationSeconds: 120),
            const Trigger(type: TriggerType.phoneStill, durationSeconds: 60),
          ],
          actions: [BlinkAction.defaultFor(ActionType.lockScreen)],
          createdAt: DateTime.now(),
        ),
      ],
      isEnabled: true,
      icon: Icons.battery_saver_rounded,
      accentColor: PresetModeType.idleLock.accentColor,
    );
  }

  /// Get all default modes
  static List<Mode> getDefaultModes() {
    return [Mode.sleepLock(), Mode.studyAlarm(), Mode.idleLock()];
  }
}
