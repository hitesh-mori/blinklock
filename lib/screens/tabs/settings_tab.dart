import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../theme/app_colors.dart';
import '../../services/settings_service.dart';

import '../../widgets/settings_group.dart';
import '../../widgets/permission_item.dart';

class SettingsTab extends StatelessWidget {
  final bool deviceAdminEnabled;
  final bool cameraGranted;
  final bool notificationGranted;
  final bool accessibilityEnabled;
  final VoidCallback onRequestDeviceAdmin;
  final VoidCallback onRevokeDeviceAdmin;
  final VoidCallback onOpenAccessibilitySettings;
  final Function(bool) onCameraPermissionChanged;
  final Function(bool) onNotificationPermissionChanged;
  final VoidCallback onOpenAppSettings;

  const SettingsTab({
    super.key,
    required this.deviceAdminEnabled,
    required this.cameraGranted,
    required this.notificationGranted,
    required this.accessibilityEnabled,
    required this.onRequestDeviceAdmin,
    required this.onRevokeDeviceAdmin,
    required this.onOpenAccessibilitySettings,
    required this.onCameraPermissionChanged,
    required this.onNotificationPermissionChanged,
    required this.onOpenAppSettings,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Enhanced Header
        Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          decoration: BoxDecoration(
            color: AppColors.primaryMedium,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                const Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                Text(
                  'Handle permissions',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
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
                SettingsGroup(
                  title: 'Permissions',
                  isDark: isDark,
                  children: [
                    PermissionItem(
                      title: 'Device Admin',
                      subtitle: 'Required for screen lock',
                      icon: Icons.admin_panel_settings_outlined,
                      granted: deviceAdminEnabled,
                      onGrant: onRequestDeviceAdmin,
                      onRevoke: onRevokeDeviceAdmin,
                    ),
                    PermissionItem(
                      title: 'Accessibility Service',
                      subtitle: 'Required for "No Touch" rules',
                      icon: Icons.accessibility_new,
                      granted: accessibilityEnabled,
                      onGrant: onOpenAccessibilitySettings,
                      onRevoke: onOpenAccessibilitySettings,
                    ),
                    PermissionItem(
                      title: 'Camera',
                      subtitle: 'Required for eye detection',
                      icon: Icons.camera_alt_outlined,
                      granted: cameraGranted,
                      onGrant: () async {
                        final status = await Permission.camera.request();
                        onCameraPermissionChanged(status.isGranted);
                        if (!status.isGranted) onOpenAppSettings();
                      },
                      onRevoke: onOpenAppSettings,
                    ),
                    PermissionItem(
                      title: 'Notifications',
                      subtitle: 'For background status',
                      icon: Icons.notifications_outlined,
                      granted: notificationGranted,
                      onGrant: () async {
                        final status = await Permission.notification.request();
                        onNotificationPermissionChanged(status.isGranted);
                        if (!status.isGranted) onOpenAppSettings();
                      },
                      onRevoke: onOpenAppSettings,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SettingsGroup(
                  title: 'Appearance',
                  isDark: isDark,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.palette_outlined,
                        color: AppColors.primaryMedium,
                      ),
                      title: const Text('Theme'),
                      trailing: DropdownButton<AppThemeMode>(
                        value: settings.themeMode,
                        underline: const SizedBox(),
                        items: AppThemeMode.values
                            .map(
                              (mode) => DropdownMenuItem(
                                value: mode,
                                child: Text(mode.displayName),
                              ),
                            )
                            .toList(),
                        onChanged: (mode) {
                          if (mode != null) settings.setThemeMode(mode);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SettingsGroup(
                  title: 'Data',
                  isDark: isDark,
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.restart_alt,
                        color: Colors.orange,
                      ),
                      title: const Text('Reset Onboarding'),
                      onTap: () {
                        settings.setOnboardingComplete(false);
                        Navigator.pushReplacementNamed(context, '/onboarding');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SettingsGroup(
                  title: 'About',
                  isDark: isDark,
                  children: [
                    const ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Version'),
                      trailing: Text('1.0.0'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings_outlined),
                      title: const Text('System Settings'),
                      subtitle: const Text('Open app permissions'),
                      onTap: onOpenAppSettings,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
