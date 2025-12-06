/// Trigger types for BlinkLock rules
/// Defines the conditions that can activate an action
enum TriggerType {
  /// Eyes closed detection via front camera
  eyesClosed,

  /// No touch/interaction detected
  noTouch,

  /// No face detected in camera
  noFaceDetected,

  /// Phone is stationary (no movement)
  phoneStill,

  /// Screen has been on for extended time
  screenOnExtended,
}

/// Extension to provide display information for triggers
extension TriggerTypeExtension on TriggerType {
  String get displayName {
    switch (this) {
      case TriggerType.eyesClosed:
        return 'Eyes Closed';
      case TriggerType.noTouch:
        return 'No Touch';
      case TriggerType.noFaceDetected:
        return 'No Face Detected';
      case TriggerType.phoneStill:
        return 'Phone Still';
      case TriggerType.screenOnExtended:
        return 'Screen On Too Long';
    }
  }

  String get description {
    switch (this) {
      case TriggerType.eyesClosed:
        return 'Activates when eyes are detected as closed';
      case TriggerType.noTouch:
        return 'Activates when no screen touch is detected';
      case TriggerType.noFaceDetected:
        return 'Activates when no face is visible to camera';
      case TriggerType.phoneStill:
        return 'Activates when phone is not moving';
      case TriggerType.screenOnExtended:
        return 'Activates when screen stays on too long';
    }
  }

  String get icon {
    switch (this) {
      case TriggerType.eyesClosed:
        return '👁️';
      case TriggerType.noTouch:
        return '👆';
      case TriggerType.noFaceDetected:
        return '🫥';
      case TriggerType.phoneStill:
        return '📱';
      case TriggerType.screenOnExtended:
        return '⏱️';
    }
  }

  /// Default duration in seconds for this trigger
  int get defaultDurationSeconds {
    switch (this) {
      case TriggerType.eyesClosed:
        return 5;
      case TriggerType.noTouch:
        return 120; // 2 minutes
      case TriggerType.noFaceDetected:
        return 30;
      case TriggerType.phoneStill:
        return 60;
      case TriggerType.screenOnExtended:
        return 300; // 5 minutes
    }
  }

  /// Whether this trigger requires camera access
  bool get requiresCamera {
    switch (this) {
      case TriggerType.eyesClosed:
      case TriggerType.noFaceDetected:
        return true;
      default:
        return false;
    }
  }
}

/// Represents a configured trigger with its parameters
class Trigger {
  final TriggerType type;
  final int durationSeconds;
  final bool isEnabled;

  const Trigger({
    required this.type,
    required this.durationSeconds,
    this.isEnabled = true,
  });

  Trigger copyWith({TriggerType? type, int? durationSeconds, bool? isEnabled}) {
    return Trigger(
      type: type ?? this.type,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.index,
      'durationSeconds': durationSeconds,
      'isEnabled': isEnabled,
    };
  }

  factory Trigger.fromJson(Map<String, dynamic> json) {
    return Trigger(
      type: TriggerType.values[json['type'] as int],
      durationSeconds: json['durationSeconds'] as int,
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  /// Create a default trigger for the given type
  factory Trigger.defaultFor(TriggerType type) {
    return Trigger(
      type: type,
      durationSeconds: type.defaultDurationSeconds,
      isEnabled: true,
    );
  }

  @override
  String toString() => 'Trigger(${type.displayName}, ${durationSeconds}s)';
}
