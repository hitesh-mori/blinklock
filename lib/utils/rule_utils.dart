import 'package:flutter/material.dart';

class RuleUtils {
  static IconData getActionIcon(String action) {
    switch (action) {
      case 'alarm':
        return Icons.notifications_active_outlined;
      case 'lock':
        return Icons.screen_lock_portrait_outlined;
      case 'overlay':
        return Icons.layers_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  static String getTriggerName(String trigger) {
    switch (trigger) {
      case 'eyes_closed':
        return 'Eyes Closed';
      case 'no_face':
        return 'No Face';
      case 'screen_touch':
        return 'Screen Touch';
      case 'no_finger_moved':
        return 'No Finger Moved';
      default:
        return trigger;
    }
  }

  static String getActionName(String action) {
    switch (action) {
      case 'alarm':
        return 'Play Alarm';
      case 'lock':
        return 'Lock Screen';
      case 'overlay':
        return 'Show Overlay';
      default:
        return action;
    }
  }
}
