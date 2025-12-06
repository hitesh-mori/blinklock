/// Action types for BlinkLock rules
/// Defines what happens when a trigger is activated
enum ActionType {
  /// Lock the device screen
  lockScreen,

  /// Dim the screen brightness
  dimScreen,

  /// Turn off the screen
  screenOff,

  /// Play an alarm sound
  playAlarm,

  /// Vibrate the device
  vibrate,

  /// Pause any playing media
  pauseMedia,

  /// Enable Do Not Disturb mode
  enableDnd,

  /// Show a notification
  showNotification,

  /// Log the event for analytics
  logEvent,
}

/// Extension to provide display information for actions
extension ActionTypeExtension on ActionType {
  String get displayName {
    switch (this) {
      case ActionType.lockScreen:
        return 'Lock Screen';
      case ActionType.dimScreen:
        return 'Dim Screen';
      case ActionType.screenOff:
        return 'Turn Off Screen';
      case ActionType.playAlarm:
        return 'Play Alarm';
      case ActionType.vibrate:
        return 'Vibrate';
      case ActionType.pauseMedia:
        return 'Pause Media';
      case ActionType.enableDnd:
        return 'Enable DND';
      case ActionType.showNotification:
        return 'Show Notification';
      case ActionType.logEvent:
        return 'Log Event';
    }
  }

  String get description {
    switch (this) {
      case ActionType.lockScreen:
        return 'Locks the device to prevent accidental use';
      case ActionType.dimScreen:
        return 'Reduces screen brightness to save battery';
      case ActionType.screenOff:
        return 'Completely turns off the display';
      case ActionType.playAlarm:
        return 'Plays an alarm sound to wake you up';
      case ActionType.vibrate:
        return 'Vibrates the device to get your attention';
      case ActionType.pauseMedia:
        return 'Pauses any playing music or video';
      case ActionType.enableDnd:
        return 'Enables Do Not Disturb mode';
      case ActionType.showNotification:
        return 'Shows a notification reminder';
      case ActionType.logEvent:
        return 'Records this event for analytics';
    }
  }

  String get iconName {
    switch (this) {
      case ActionType.lockScreen:
        return 'lock';
      case ActionType.dimScreen:
        return 'brightness_low';
      case ActionType.screenOff:
        return 'screen_lock_portrait';
      case ActionType.playAlarm:
        return 'alarm';
      case ActionType.vibrate:
        return 'vibration';
      case ActionType.pauseMedia:
        return 'pause_circle';
      case ActionType.enableDnd:
        return 'do_not_disturb';
      case ActionType.showNotification:
        return 'notifications';
      case ActionType.logEvent:
        return 'analytics';
    }
  }

  /// Whether this action requires special permissions
  bool get requiresSpecialPermission {
    switch (this) {
      case ActionType.lockScreen:
        return true; // Requires Device Admin
      case ActionType.enableDnd:
        return true; // Requires DND access
      default:
        return false;
    }
  }

  /// Category for grouping in UI
  ActionCategory get category {
    switch (this) {
      case ActionType.lockScreen:
      case ActionType.dimScreen:
      case ActionType.screenOff:
        return ActionCategory.screen;
      case ActionType.playAlarm:
      case ActionType.vibrate:
        return ActionCategory.alert;
      case ActionType.pauseMedia:
      case ActionType.enableDnd:
        return ActionCategory.media;
      case ActionType.showNotification:
      case ActionType.logEvent:
        return ActionCategory.system;
    }
  }
}

/// Categories for grouping actions
enum ActionCategory { screen, alert, media, system }

extension ActionCategoryExtension on ActionCategory {
  String get displayName {
    switch (this) {
      case ActionCategory.screen:
        return 'Screen Actions';
      case ActionCategory.alert:
        return 'Alert Actions';
      case ActionCategory.media:
        return 'Media Actions';
      case ActionCategory.system:
        return 'System Actions';
    }
  }
}

/// Represents a configured action with its parameters
class BlinkAction {
  final ActionType type;
  final bool isEnabled;
  final Map<String, dynamic> parameters;

  const BlinkAction({
    required this.type,
    this.isEnabled = true,
    this.parameters = const {},
  });

  BlinkAction copyWith({
    ActionType? type,
    bool? isEnabled,
    Map<String, dynamic>? parameters,
  }) {
    return BlinkAction(
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      parameters: parameters ?? this.parameters,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.index,
      'isEnabled': isEnabled,
      'parameters': parameters,
    };
  }

  factory BlinkAction.fromJson(Map<String, dynamic> json) {
    return BlinkAction(
      type: ActionType.values[json['type'] as int],
      isEnabled: json['isEnabled'] as bool? ?? true,
      parameters: Map<String, dynamic>.from(json['parameters'] ?? {}),
    );
  }

  /// Create a default action for the given type
  factory BlinkAction.defaultFor(ActionType type) {
    return BlinkAction(type: type, isEnabled: true, parameters: {});
  }

  @override
  String toString() => 'BlinkAction(${type.displayName})';
}
