import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/mode.dart';
import '../models/event_log.dart';
import '../models/trigger.dart';
import '../models/action.dart';

/// Controller for managing BlinkLock's eye guard functionality
/// Communicates with native Android via MethodChannel
class EyeGuardController extends ChangeNotifier {
  // ============ CONSTANTS ============
  static const String _channelName = 'com.blinklock/eye_guard';
  static const MethodChannel _channel = MethodChannel(_channelName);

  // ============ STATE ============
  bool _isActive = false;
  bool _isInitialized = false;
  Mode? _activeMode;
  String? _lastError;
  final List<EventLog> _recentEvents = [];

  // ============ GETTERS ============
  bool get isActive => _isActive;
  bool get isInitialized => _isInitialized;
  Mode? get activeMode => _activeMode;
  String? get lastError => _lastError;
  List<EventLog> get recentEvents => List.unmodifiable(_recentEvents);

  // ============ INITIALIZATION ============

  /// Initialize the controller and sync with native state
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set up method call handler for callbacks from native
      _channel.setMethodCallHandler(_handleNativeCall);

      // Sync current state from native
      await _syncStateFromNative();

      _isInitialized = true;
      _lastError = null;
      notifyListeners();
    } catch (e) {
      _lastError = 'Failed to initialize: $e';
      debugPrint('EyeGuardController: $_lastError');
      notifyListeners();
    }
  }

  /// Sync state from native side (SharedPreferences)
  Future<void> _syncStateFromNative() async {
    try {
      final result = await _channel.invokeMethod<Map>('getState');
      if (result != null) {
        _isActive = result['isActive'] as bool? ?? false;
        final modeId = result['activeModeId'] as String?;
        if (modeId != null) {
          _activeMode = _getModeById(modeId);
        }
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to sync state: ${e.message}');
      // Default to inactive if we can't sync
      _isActive = false;
    }
  }

  // ============ CONTROL METHODS ============

  /// Start BlinkLock protection with the specified mode
  Future<bool> startGuard({Mode? mode}) async {
    try {
      _lastError = null;

      final modeToUse = mode ?? _activeMode ?? Mode.sleepLock();

      final result = await _channel.invokeMethod<bool>('startEyeGuard', {
        'modeId': modeToUse.id,
        'modeName': modeToUse.name,
        'requiresCamera': modeToUse.rules.any((r) => r.requiresCamera),
      });

      if (result == true) {
        _isActive = true;
        _activeMode = modeToUse;
        _addEvent(EventLog.guardEnabled(modeId: modeToUse.id));
        notifyListeners();
        return true;
      }

      _lastError = 'Failed to start guard';
      notifyListeners();
      return false;
    } on PlatformException catch (e) {
      _lastError = e.message ?? 'Platform error';
      debugPrint('Failed to start guard: ${e.message}');
      notifyListeners();
      return false;
    }
  }

  /// Stop BlinkLock protection
  Future<bool> stopGuard() async {
    try {
      _lastError = null;

      final result = await _channel.invokeMethod<bool>('stopEyeGuard');

      if (result == true) {
        _isActive = false;
        _addEvent(EventLog.guardDisabled());
        notifyListeners();
        return true;
      }

      _lastError = 'Failed to stop guard';
      notifyListeners();
      return false;
    } on PlatformException catch (e) {
      _lastError = e.message ?? 'Platform error';
      debugPrint('Failed to stop guard: ${e.message}');
      notifyListeners();
      return false;
    }
  }

  /// Toggle BlinkLock protection
  Future<bool> toggleGuard({Mode? mode}) async {
    if (_isActive) {
      return stopGuard();
    } else {
      return startGuard(mode: mode);
    }
  }

  /// Change the active mode
  Future<bool> setMode(Mode mode) async {
    try {
      _lastError = null;

      final result = await _channel.invokeMethod<bool>('setMode', {
        'modeId': mode.id,
        'modeName': mode.name,
      });

      if (result == true) {
        _activeMode = mode;
        notifyListeners();
        return true;
      }

      return false;
    } on PlatformException catch (e) {
      _lastError = e.message ?? 'Platform error';
      debugPrint('Failed to set mode: ${e.message}');
      notifyListeners();
      return false;
    }
  }

  // ============ PERMISSION METHODS ============

  /// Check if all required permissions are granted
  Future<Map<String, bool>> checkPermissions() async {
    try {
      final result = await _channel.invokeMethod<Map>('checkPermissions');
      return Map<String, bool>.from(result ?? {});
    } on PlatformException catch (e) {
      debugPrint('Failed to check permissions: ${e.message}');
      return {};
    }
  }

  /// Request camera permission
  Future<bool> requestCameraPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestCameraPermission',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to request camera: ${e.message}');
      return false;
    }
  }

  /// Request device admin permission (for screen lock)
  Future<bool> requestDeviceAdmin() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestDeviceAdmin');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to request device admin: ${e.message}');
      return false;
    }
  }

  /// Request notification permission
  Future<bool> requestNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestNotificationPermission',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to request notification: ${e.message}');
      return false;
    }
  }

  /// Request battery optimization exemption
  Future<bool> requestBatteryOptimization() async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'requestBatteryOptimization',
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to request battery optimization: ${e.message}');
      return false;
    }
  }

  // ============ NATIVE CALLBACKS ============

  /// Handle method calls from native side
  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onTriggerDetected':
        _handleTriggerDetected(call.arguments as Map);
        break;
      case 'onActionExecuted':
        _handleActionExecuted(call.arguments as Map);
        break;
      case 'onStateChanged':
        _handleStateChanged(call.arguments as Map);
        break;
      case 'onError':
        _handleError(call.arguments as Map);
        break;
    }
    return null;
  }

  void _handleTriggerDetected(Map args) {
    final triggerIndex = args['triggerType'] as int?;
    if (triggerIndex != null) {
      final trigger = TriggerType.values[triggerIndex];
      _addEvent(EventLog.triggerDetected(trigger, modeId: _activeMode?.id));
      notifyListeners();
    }
  }

  void _handleActionExecuted(Map args) {
    final actionIndex = args['actionType'] as int?;
    if (actionIndex != null) {
      final action = ActionType.values[actionIndex];
      _addEvent(EventLog.actionExecuted(action));
      notifyListeners();
    }
  }

  void _handleStateChanged(Map args) {
    _isActive = args['isActive'] as bool? ?? false;
    notifyListeners();
  }

  void _handleError(Map args) {
    _lastError = args['message'] as String?;
    notifyListeners();
  }

  // ============ HELPER METHODS ============

  void _addEvent(EventLog event) {
    _recentEvents.insert(0, event);
    // Keep only last 50 events in memory
    if (_recentEvents.length > 50) {
      _recentEvents.removeLast();
    }
  }

  Mode? _getModeById(String modeId) {
    final defaultModes = Mode.getDefaultModes();
    try {
      return defaultModes.firstWhere((m) => m.id == modeId);
    } catch (_) {
      return null;
    }
  }

  /// Clear any error state
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    super.dispose();
  }
}
