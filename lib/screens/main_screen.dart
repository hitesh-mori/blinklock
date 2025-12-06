import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';

import '../../theme/app_colors.dart';

import '../models/app_mode.dart';
import '../models/custom_rule.dart';

import '../screens/tabs/home_tab.dart';
import '../screens/tabs/modes_tab.dart';
import '../screens/tabs/rules_tab.dart';
import '../screens/tabs/settings_tab.dart';
import '../widgets/custom_bottom_nav.dart';

/// Main screen with bottom navigation - Enhanced UI version
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;

  // State variables
  bool _isMonitoring = false;
  int _thresholdSeconds = 5;
  AppMode _selectedMode = AppMode.sleepLock;

  // Live Tracking State
  bool _isFaceDetected = false;
  bool _areEyesClosed = false;
  bool _isScreenActive = false;
  Timer? _screenActiveTimer;

  // Permissions
  bool _deviceAdminEnabled = false;
  bool _cameraGranted = false;
  bool _notificationGranted = false;
  bool _accessibilityEnabled = false;

  // Custom alarm
  String? _customAlarmUri;
  String _customAlarmTitle = 'Default Alarm';
  List<Map<String, String>> _systemRingtones = [];

  // Custom Rules with Search
  List<CustomRule> _customRules = [];

  static const _channel = MethodChannel('com.blinklock/eye_guard');
  static const _eventChannel = EventChannel('com.blinklock/status_events');
  StreamSubscription? _statusSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    _checkAllPermissions();
    _checkServiceStatus();
    _loadSystemRingtones();
    _listenToStatusEvents();
    _setupMethodChannel();
  }

  void _setupMethodChannel() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'toggleMonitoring') {
        if (_isMonitoring) {
          _stopMonitoring();
        } else {
          _startMonitoring();
        }
      } else if (call.method == 'startMonitoring') {
        // Widget requested start - always start
        if (!_isMonitoring) {
          _startMonitoring();
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAllPermissions();
      _checkServiceStatus();
    }
  }

  Future<void> _loadSystemRingtones() async {
    try {
      final result = await _channel.invokeMethod('getSystemRingtones');
      if (result != null) {
        setState(() {
          _systemRingtones = (result as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading ringtones: $e');
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load custom rules
    final rulesJson = prefs.getString('custom_rules');
    if (rulesJson != null) {
      final List<dynamic> rulesList = jsonDecode(rulesJson);
      setState(() {
        _customRules = rulesList.map((r) => CustomRule.fromJson(r)).toList();
      });
    }

    // Load settings
    _thresholdSeconds = prefs.getInt('threshold_seconds') ?? 5;
    _customAlarmUri = prefs.getString('custom_alarm_uri');
    _customAlarmTitle =
        prefs.getString('custom_alarm_title') ?? 'Default Alarm';
  }

  Future<void> _saveRules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'custom_rules',
      jsonEncode(_customRules.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> _saveAlarmPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (_customAlarmUri != null) {
      await prefs.setString('custom_alarm_uri', _customAlarmUri!);
      await prefs.setString('custom_alarm_title', _customAlarmTitle);
    } else {
      await prefs.remove('custom_alarm_uri');
      await prefs.remove('custom_alarm_title');
    }
  }

  Future<void> _checkAllPermissions() async {
    final camera = await Permission.camera.status;
    final notification = await Permission.notification.status;

    setState(() {
      _cameraGranted = camera.isGranted;
      _notificationGranted = notification.isGranted;
    });

    _checkDeviceAdmin();
    _checkAccessibilityPermission();
  }

  Future<void> _checkDeviceAdmin() async {
    try {
      final result = await _channel.invokeMethod<bool>('isDeviceAdminActive');
      setState(() => _deviceAdminEnabled = result ?? false);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _updateWidget(bool isMonitoring) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save status
      await HomeWidget.saveWidgetData<bool>('isMonitoring', isMonitoring);

      // Save display details
      await HomeWidget.saveWidgetData<String>(
        'mode',
        _selectedMode == AppMode.sleepLock
            ? 'Sleep Lock'
            : (_selectedMode == AppMode.studyMode
                  ? 'Study Mode'
                  : 'Custom Rules'),
      );

      await HomeWidget.saveWidgetData<String>(
        'threshold',
        '${_thresholdSeconds}s',
      );
      await HomeWidget.saveWidgetData<String>('alarm', _customAlarmTitle);

      if (isMonitoring) {
        // If starting/monitoring, save the start time if not already set
        final startTime = prefs.getInt('session_start_timestamp');
        if (startTime == null || !isMonitoring) {
          // We ideally should have set this in _startMonitoring.
          // checks below.
        }
      } else {
        await HomeWidget.saveWidgetData<int>('session_start', 0);
      }

      // Save configuration for Native Service Start (if needed later)
      // This allows the Native Widget Receiver to read these values to start service
      await prefs.setInt('config_threshold', _thresholdSeconds);
      await prefs.setString(
        'config_mode',
        _selectedMode == AppMode.sleepLock
            ? 'sleep_lock'
            : (_selectedMode == AppMode.studyMode
                  ? 'study_mode'
                  : 'custom_rules'),
      );
      if (_customAlarmUri != null) {
        await prefs.setString('config_alarm_uri', _customAlarmUri!);
      } else {
        await prefs.remove('config_alarm_uri');
      }
      // Rules are already in 'custom_rules' pref

      await HomeWidget.updateWidget(
        name: 'BlinkLockWidget',
        androidName: 'BlinkLockWidget',
      );
    } catch (e) {
      debugPrint('Error updating widget: $e');
    }
  }

  Future<void> _checkServiceStatus() async {
    try {
      final result = await _channel.invokeMethod<bool>('isServiceRunning');
      setState(() => _isMonitoring = result ?? false);
      _updateWidget(result ?? false);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _startMonitoring() async {
    if (!_cameraGranted) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        _showSnackbar('Camera permission is required');
        return;
      }
      setState(() => _cameraGranted = true);
    }

    if (_selectedMode == AppMode.sleepLock && !_deviceAdminEnabled) {
      _showDeviceAdminDialog();
      return;
    }

    try {
      // Get enabled rules
      final enabledRules = _customRules.where((r) => r.isEnabled).toList();
      final rulesJson = jsonEncode(
        enabledRules.map((r) => r.toJson()).toList(),
      );

      await _channel.invokeMethod('startBackgroundService', {
        'threshold': _thresholdSeconds,
        'mode': _selectedMode == AppMode.sleepLock
            ? 'sleep_lock'
            : (_selectedMode == AppMode.studyMode
                  ? 'study_mode'
                  : 'custom_rules'),
        'alarmUri': _customAlarmUri,
        'rules': rulesJson,
      });

      // Save start timestamp
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt('session_start_timestamp', now);
      await HomeWidget.saveWidgetData<int>('session_start', now);

      setState(() {
        _isMonitoring = true;
      });
      _updateWidget(true);

      _showSnackbar('BlinkLock active! You can use other apps now.');
    } catch (e) {
      _showSnackbar('Failed to start: $e');
    }
  }

  Future<void> _stopMonitoring() async {
    try {
      await _channel.invokeMethod('stopBackgroundService');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_start_timestamp');
      await HomeWidget.saveWidgetData<int>('session_start', 0);

      setState(() {
        _isMonitoring = false;
      });
      _updateWidget(false);
    } catch (e) {
      _showSnackbar('Failed to stop: $e');
    }
  }

  Future<void> _pickCustomAlarm() async {
    // Request storage permissions
    if (await Permission.audio.request().isGranted ||
        await Permission.storage.request().isGranted) {
      try {
        final result = await _channel.invokeMethod('pickRingtone');
        if (result != null) {
          setState(() {
            _customAlarmUri = result['uri'];
            _customAlarmTitle = result['title'] ?? 'Custom Alarm';
          });
          _saveAlarmPreference();
          _showSnackbar('Alarm set: $_customAlarmTitle');
        }
      } catch (e) {
        _showSnackbar('Failed to pick alarm: $e');
      }
    } else {
      _showSnackbar('Storage permission required to pick alarm');
      openAppSettings();
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showDeviceAdminDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings, color: AppColors.primaryMedium),
            const SizedBox(width: 12),
            const Text('Device Admin Required'),
          ],
        ),
        content: const Text(
          'To lock your screen automatically, BlinkLock needs Device Administrator permission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMedium,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              _requestDeviceAdmin();
            },
            child: const Text('Enable Now'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestDeviceAdmin() async {
    try {
      await _channel.invokeMethod('requestDeviceAdmin');
      await Future.delayed(const Duration(seconds: 2));
      _checkDeviceAdmin();
    } catch (e) {}
  }

  Future<void> _revokeDeviceAdmin() async {
    try {
      await _channel.invokeMethod('revokeDeviceAdmin');
      await Future.delayed(const Duration(milliseconds: 500));
      _checkDeviceAdmin();
      _showSnackbar('Device Admin permission revoked');
    } catch (e) {
      _showSnackbar('Failed to revoke');
    }
  }

  void _listenToStatusEvents() {
    _statusSubscription = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map) {
          final type = event['type'];

          if (type == 'status') {
            setState(() {
              _isFaceDetected = event['faceDetected'] ?? false;
              _areEyesClosed = event['eyesClosed'] ?? false;
            });
          } else if (type == 'interaction') {
            setState(() {
              _isScreenActive = true;
            });
            _screenActiveTimer?.cancel();
            _screenActiveTimer = Timer(const Duration(milliseconds: 1000), () {
              if (mounted) {
                setState(() => _isScreenActive = false);
              }
            });
          } else if (type == 'stopped') {
            setState(() {
              _isMonitoring = false;
            });
            _updateWidget(false);
          }
        }
      },
      onError: (error) {
        debugPrint('Error receiving status events: $error');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeTab(
            isMonitoring: _isMonitoring,
            onStartMonitoring: _startMonitoring,
            onStopMonitoring: _stopMonitoring,
            selectedMode: _selectedMode,
            thresholdSeconds: _thresholdSeconds,
            customRules: _customRules,
            customAlarmTitle: _customAlarmTitle,
            isFaceDetected: _isFaceDetected,
            areEyesClosed: _areEyesClosed,
            isScreenActive: _isScreenActive,
            onThresholdChanged: (val) async {
              setState(() => _thresholdSeconds = val);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setInt('threshold_seconds', val);
              _updateWidget(_isMonitoring);
            },
          ),
          ModesTab(
            selectedMode: _selectedMode,
            isMonitoring: _isMonitoring,
            customAlarmTitle: _customAlarmTitle,
            customAlarmUri: _customAlarmUri,
            systemRingtones: _systemRingtones,
            onModeChanged: (mode, threshold) {
              setState(() {
                _selectedMode = mode;
                _thresholdSeconds = threshold;
              });
              _updateWidget(_isMonitoring);
            },
            onPickAlarm: _pickCustomAlarm,
            onSelectRingtone: (uri, title) {
              setState(() {
                _customAlarmUri = uri;
                _customAlarmTitle = title;
              });
              _saveAlarmPreference();
              _updateWidget(_isMonitoring);
            },
            onResetAlarm: () {
              setState(() {
                _customAlarmUri = null;
                _customAlarmTitle = 'Default Alarm';
              });
              _saveAlarmPreference();
              _updateWidget(_isMonitoring);
            },
          ),
          RulesTab(
            customRules: _customRules,
            isMonitoring: _isMonitoring,
            onRuleAdded: (newRule) {
              setState(() {
                _customRules.add(newRule);
              });
              _saveRules();
            },
            onRuleUpdated: (updatedRule) {
              setState(() {
                final index = _customRules.indexWhere(
                  (r) => r.id == updatedRule.id,
                );
                if (index != -1) {
                  _customRules[index] = updatedRule;
                }
              });
              _saveRules();
            },
            onRuleDeleted: (rule) {
              setState(() => _customRules.remove(rule));
              _saveRules();
            },
            onCheckAccessibility: _checkAccessibilityPermission,
            onPickRingtone: () async {
              try {
                final result = await _channel.invokeMethod('pickRingtone');
                if (result != null) {
                  return Map<dynamic, dynamic>.from(result);
                }
              } catch (e) {
                // ignore
              }
              return null;
            },
          ),
          SettingsTab(
            deviceAdminEnabled: _deviceAdminEnabled,
            cameraGranted: _cameraGranted,
            notificationGranted: _notificationGranted,
            accessibilityEnabled: _accessibilityEnabled,
            onRequestDeviceAdmin: _requestDeviceAdmin,
            onRevokeDeviceAdmin: _revokeDeviceAdmin,
            onOpenAccessibilitySettings: () =>
                _channel.invokeMethod('openAccessibilitySettings'),
            onCameraPermissionChanged: (granted) =>
                setState(() => _cameraGranted = granted),
            onNotificationPermissionChanged: (granted) =>
                setState(() => _notificationGranted = granted),
            onOpenAppSettings: openAppSettings,
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Future<void> _checkAccessibilityPermission() async {
    try {
      final isEnabled = await _channel.invokeMethod('isAccessibilityEnabled');
      setState(() => _accessibilityEnabled = isEnabled);
      if (!isEnabled) {
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Permission Required'),
            content: const Text(
              'To detect screen touches, you need to enable the Accessibility Service for BlinkLock.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _channel.invokeMethod('openAccessibilitySettings');
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      debugPrint('Error checking accessibility: $e');
    }
  }
}
