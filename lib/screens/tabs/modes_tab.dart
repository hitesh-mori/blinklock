import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/app_mode.dart';
import '../../widgets/mode_card.dart';
import '../../widgets/alarm_selector.dart';

class ModesTab extends StatelessWidget {
  final AppMode selectedMode;
  final bool isMonitoring;
  final String customAlarmTitle;
  final String? customAlarmUri;
  final List<Map<String, String>> systemRingtones;
  final Function(AppMode, int) onModeChanged;
  final VoidCallback onPickAlarm;
  final Function(String, String) onSelectRingtone;
  final VoidCallback onResetAlarm;

  const ModesTab({
    super.key,
    required this.selectedMode,
    required this.isMonitoring,
    required this.customAlarmTitle,
    required this.customAlarmUri,
    required this.systemRingtones,
    required this.onModeChanged,
    required this.onPickAlarm,
    required this.onSelectRingtone,
    required this.onResetAlarm,
  });

  String _getModeName() {
    switch (selectedMode) {
      case AppMode.sleepLock:
        return 'Sleep Lock';
      case AppMode.studyMode:
        return 'Study Mode';
      case AppMode.customRules:
        return 'Custom Rules';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Enhanced Header with status
        Container(
          decoration: BoxDecoration(
            color: AppColors.primaryMedium,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row
                  Row(
                    children: [
                      const Text(
                        'Modes',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Choose your style',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Active status row
                  Row(
                    children: [
                      // Active Mode chip
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selectedMode == AppMode.sleepLock
                                    ? Icons.lock_outline
                                    : selectedMode == AppMode.studyMode
                                    ? Icons.notifications_active_outlined
                                    : Icons.tune,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Active Mode',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white.withOpacity(0.7),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      _getModeName(),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Active Alarm chip
                      if (selectedMode != AppMode.customRules)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.music_note,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Alarm',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.white.withOpacity(0.7),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        customAlarmTitle,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ModeCard(
                  mode: AppMode.sleepLock,
                  title: 'Sleep Lock',
                  subtitle:
                      'Automatically locks your screen when you fall asleep',
                  icon: Icons.lock_outline,
                  isDark: isDark,
                  isSelected: selectedMode == AppMode.sleepLock,
                  onTap: () {
                    if (isMonitoring) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Please stop monitoring to change mode',
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    } else {
                      onModeChanged(AppMode.sleepLock, 5);
                    }
                  },
                ),
                const SizedBox(height: 12),
                ModeCard(
                  mode: AppMode.studyMode,
                  title: 'Study Mode',
                  subtitle: 'Plays alarm to wake you up when drowsy',
                  icon: Icons.notifications_active_outlined,
                  isDark: isDark,
                  isSelected: selectedMode == AppMode.studyMode,
                  onTap: () {
                    if (isMonitoring) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Please stop monitoring to change mode',
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    } else {
                      onModeChanged(AppMode.studyMode, 3);
                    }
                  },
                ),
                const SizedBox(height: 12),
                ModeCard(
                  mode: AppMode.customRules,
                  title: 'Custom Rules',
                  subtitle: 'Define your own rules and triggers',
                  icon: Icons.tune,
                  isDark: isDark,
                  isSelected: selectedMode == AppMode.customRules,
                  onTap: () {
                    if (isMonitoring) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Please stop monitoring to change mode',
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                    } else {
                      onModeChanged(AppMode.customRules, 5);
                    }
                  },
                ),
                if (selectedMode != AppMode.customRules) ...[
                  const SizedBox(height: 32),

                  // Alarm Settings
                  Text(
                    'ALARM SETTINGS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500],
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AlarmSelector(
                    isDark: isDark,
                    isMonitoring: isMonitoring,
                    customAlarmTitle: customAlarmTitle,
                    customAlarmUri: customAlarmUri,
                    systemRingtones: systemRingtones,
                    onPickAlarm: onPickAlarm,
                    onSelectRingtone: onSelectRingtone,
                    onReset: onResetAlarm,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
