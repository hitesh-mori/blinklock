import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mode.dart';

/// Sensitivity level for trigger detection
enum SensitivityLevel { low, medium, high }

extension SensitivityLevelExtension on SensitivityLevel {
  String get displayName {
    switch (this) {
      case SensitivityLevel.low:
        return 'Low';
      case SensitivityLevel.medium:
        return 'Medium';
      case SensitivityLevel.high:
        return 'High';
    }
  }

  String get description {
    switch (this) {
      case SensitivityLevel.low:
        return 'Longer detection time, fewer false triggers';
      case SensitivityLevel.medium:
        return 'Balanced detection';
      case SensitivityLevel.high:
        return 'Quick detection, may have more false triggers';
    }
  }

  /// Multiplier for trigger durations (lower = faster triggers)
  double get durationMultiplier {
    switch (this) {
      case SensitivityLevel.low:
        return 1.5;
      case SensitivityLevel.medium:
        return 1.0;
      case SensitivityLevel.high:
        return 0.5;
    }
  }
}

/// Theme mode preference
enum AppThemeMode { light, dark, system }

extension AppThemeModeExtension on AppThemeMode {
  String get displayName {
    switch (this) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.system:
        return 'System';
    }
  }

  IconData get icon {
    switch (this) {
      case AppThemeMode.light:
        return Icons.light_mode_rounded;
      case AppThemeMode.dark:
        return Icons.dark_mode_rounded;
      case AppThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }

  ThemeMode get themeMode {
    switch (this) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}

/// Service for managing app settings
class SettingsService extends ChangeNotifier {
  SharedPreferences? _prefs;

  // ============ SETTINGS STATE ============
  bool _onboardingComplete = false;
  AppThemeMode _themeMode = AppThemeMode.system;
  SensitivityLevel _sensitivity = SensitivityLevel.medium;
  TimeOfDay _activeStartTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _activeEndTime = const TimeOfDay(hour: 6, minute: 0);
  bool _storeAnalytics = true;
  String _selectedModeId = 'sleep_lock';
  bool _showOnboardingTips = true;

  // ============ GETTERS ============
  bool get onboardingComplete => _onboardingComplete;
  AppThemeMode get themeMode => _themeMode;
  SensitivityLevel get sensitivity => _sensitivity;
  TimeOfDay get activeStartTime => _activeStartTime;
  TimeOfDay get activeEndTime => _activeEndTime;
  bool get storeAnalytics => _storeAnalytics;
  String get selectedModeId => _selectedModeId;
  bool get showOnboardingTips => _showOnboardingTips;

  // ============ KEYS ============
  static const String _keyOnboardingComplete = 'onboarding_complete';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keySensitivity = 'sensitivity';
  static const String _keyActiveStartHour = 'active_start_hour';
  static const String _keyActiveStartMinute = 'active_start_minute';
  static const String _keyActiveEndHour = 'active_end_hour';
  static const String _keyActiveEndMinute = 'active_end_minute';
  static const String _keyStoreAnalytics = 'store_analytics';
  static const String _keySelectedModeId = 'selected_mode_id';
  static const String _keyShowOnboardingTips = 'show_onboarding_tips';

  // ============ INITIALIZATION ============

  /// Initialize settings from SharedPreferences
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _loadSettings();
    notifyListeners();
  }

  void _loadSettings() {
    if (_prefs == null) return;

    _onboardingComplete = _prefs!.getBool(_keyOnboardingComplete) ?? false;

    final themeModeIndex = _prefs!.getInt(_keyThemeMode);
    if (themeModeIndex != null && themeModeIndex < AppThemeMode.values.length) {
      _themeMode = AppThemeMode.values[themeModeIndex];
    }

    final sensitivityIndex = _prefs!.getInt(_keySensitivity);
    if (sensitivityIndex != null &&
        sensitivityIndex < SensitivityLevel.values.length) {
      _sensitivity = SensitivityLevel.values[sensitivityIndex];
    }

    final startHour = _prefs!.getInt(_keyActiveStartHour);
    final startMinute = _prefs!.getInt(_keyActiveStartMinute);
    if (startHour != null && startMinute != null) {
      _activeStartTime = TimeOfDay(hour: startHour, minute: startMinute);
    }

    final endHour = _prefs!.getInt(_keyActiveEndHour);
    final endMinute = _prefs!.getInt(_keyActiveEndMinute);
    if (endHour != null && endMinute != null) {
      _activeEndTime = TimeOfDay(hour: endHour, minute: endMinute);
    }

    _storeAnalytics = _prefs!.getBool(_keyStoreAnalytics) ?? true;
    _selectedModeId = _prefs!.getString(_keySelectedModeId) ?? 'sleep_lock';
    _showOnboardingTips = _prefs!.getBool(_keyShowOnboardingTips) ?? true;
  }

  // ============ SETTERS ============

  Future<void> setOnboardingComplete(bool value) async {
    _onboardingComplete = value;
    await _prefs?.setBool(_keyOnboardingComplete, value);
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setInt(_keyThemeMode, mode.index);
    notifyListeners();
  }

  Future<void> setSensitivity(SensitivityLevel level) async {
    _sensitivity = level;
    await _prefs?.setInt(_keySensitivity, level.index);
    notifyListeners();
  }

  Future<void> setActiveTimeRange(TimeOfDay start, TimeOfDay end) async {
    _activeStartTime = start;
    _activeEndTime = end;
    await _prefs?.setInt(_keyActiveStartHour, start.hour);
    await _prefs?.setInt(_keyActiveStartMinute, start.minute);
    await _prefs?.setInt(_keyActiveEndHour, end.hour);
    await _prefs?.setInt(_keyActiveEndMinute, end.minute);
    notifyListeners();
  }

  Future<void> setStoreAnalytics(bool value) async {
    _storeAnalytics = value;
    await _prefs?.setBool(_keyStoreAnalytics, value);
    notifyListeners();
  }

  Future<void> setSelectedModeId(String modeId) async {
    _selectedModeId = modeId;
    await _prefs?.setString(_keySelectedModeId, modeId);
    notifyListeners();
  }

  Future<void> setShowOnboardingTips(bool value) async {
    _showOnboardingTips = value;
    await _prefs?.setBool(_keyShowOnboardingTips, value);
    notifyListeners();
  }

  // ============ HELPER METHODS ============

  /// Get the selected mode object
  Mode getSelectedMode() {
    final modes = Mode.getDefaultModes();
    try {
      return modes.firstWhere((m) => m.id == _selectedModeId);
    } catch (_) {
      return modes.first;
    }
  }

  /// Get formatted active time range string
  String get activeTimeRangeText {
    return '${_formatTimeOfDay(_activeStartTime)} - ${_formatTimeOfDay(_activeEndTime)}';
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// Check if current time is within active time range
  bool isWithinActiveTime() {
    final now = TimeOfDay.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = _activeStartTime.hour * 60 + _activeStartTime.minute;
    final endMinutes = _activeEndTime.hour * 60 + _activeEndTime.minute;

    if (startMinutes <= endMinutes) {
      // Normal range (e.g., 9:00 - 17:00)
      return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
    } else {
      // Overnight range (e.g., 22:00 - 06:00)
      return nowMinutes >= startMinutes || nowMinutes <= endMinutes;
    }
  }

  /// Reset all settings to defaults
  Future<void> resetToDefaults() async {
    await _prefs?.clear();
    _onboardingComplete = false;
    _themeMode = AppThemeMode.system;
    _sensitivity = SensitivityLevel.medium;
    _activeStartTime = const TimeOfDay(hour: 22, minute: 0);
    _activeEndTime = const TimeOfDay(hour: 6, minute: 0);
    _storeAnalytics = true;
    _selectedModeId = 'sleep_lock';
    _showOnboardingTips = true;
    notifyListeners();
  }
}
