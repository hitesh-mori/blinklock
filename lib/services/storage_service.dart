import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_log.dart';
import '../models/rule.dart';
import '../models/trigger.dart';
import '../models/action.dart';

/// Service for local data storage
class StorageService {
  SharedPreferences? _prefs;

  static const String _keyEventLogs = 'event_logs';
  static const String _keyCustomRules = 'custom_rules';

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveEventLogs(List<EventLog> logs) async {
    if (_prefs == null) return;
    final jsonList = logs.map((e) => e.toJson()).toList();
    await _prefs!.setString(_keyEventLogs, jsonEncode(jsonList));
  }

  Future<List<EventLog>> loadEventLogs() async {
    if (_prefs == null) return [];
    final jsonString = _prefs!.getString(_keyEventLogs);
    if (jsonString == null) return [];
    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((e) => EventLog.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addEventLog(EventLog log) async {
    final logs = await loadEventLogs();
    logs.insert(0, log);
    if (logs.length > 1000) logs.removeRange(1000, logs.length);
    await saveEventLogs(logs);
  }

  Future<void> clearEventLogs() async {
    await _prefs?.remove(_keyEventLogs);
  }

  Future<void> saveCustomRules(List<Rule> rules) async {
    if (_prefs == null) return;
    final jsonList = rules.map((r) => r.toJson()).toList();
    await _prefs!.setString(_keyCustomRules, jsonEncode(jsonList));
  }

  Future<List<Rule>> loadCustomRules() async {
    if (_prefs == null) return [];
    final jsonString = _prefs!.getString(_keyCustomRules);
    if (jsonString == null) return [];
    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((r) => Rule.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomRule(Rule rule) async {
    final rules = await loadCustomRules();
    final index = rules.indexWhere((r) => r.id == rule.id);
    if (index >= 0) {
      rules[index] = rule;
    } else {
      rules.add(rule);
    }
    await saveCustomRules(rules);
  }

  Future<void> deleteCustomRule(String ruleId) async {
    final rules = await loadCustomRules();
    rules.removeWhere((r) => r.id == ruleId);
    await saveCustomRules(rules);
  }

  Future<AnalyticsSummary> getAnalyticsSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final logs = await loadEventLogs();
    final filteredLogs = logs.where((log) {
      if (startDate != null && log.timestamp.isBefore(startDate)) return false;
      if (endDate != null && log.timestamp.isAfter(endDate)) return false;
      return true;
    }).toList();

    final triggerCounts = <TriggerType, int>{};
    final actionCounts = <ActionType, int>{};
    int totalAutoLocks = 0, totalAlarms = 0, totalTriggers = 0;

    for (final log in filteredLogs) {
      if (log.type == EventLogType.triggerDetected && log.triggerType != null) {
        totalTriggers++;
        triggerCounts[log.triggerType!] =
            (triggerCounts[log.triggerType!] ?? 0) + 1;
      }
      if (log.type == EventLogType.actionExecuted && log.actionType != null) {
        actionCounts[log.actionType!] =
            (actionCounts[log.actionType!] ?? 0) + 1;
        if (log.actionType == ActionType.lockScreen) totalAutoLocks++;
        if (log.actionType == ActionType.playAlarm) totalAlarms++;
      }
    }

    final hourlyMap = <int, HourlyData>{};
    for (final log in filteredLogs) {
      final hour = log.timestamp.hour;
      hourlyMap[hour] ??= HourlyData();
      if (log.type == EventLogType.triggerDetected) hourlyMap[hour]!.triggers++;
      if (log.type == EventLogType.actionExecuted) hourlyMap[hour]!.actions++;
    }

    final hourlyActivity =
        hourlyMap.entries
            .map(
              (e) => HourlyActivity(
                hour: e.key,
                triggerCount: e.value.triggers,
                actionCount: e.value.actions,
              ),
            )
            .toList()
          ..sort((a, b) => a.hour.compareTo(b.hour));

    return AnalyticsSummary(
      totalAutoLocks: totalAutoLocks,
      totalAlarms: totalAlarms,
      totalTriggers: totalTriggers,
      averageSleepDetectionTime: Duration.zero,
      triggerCounts: triggerCounts,
      actionCounts: actionCounts,
      hourlyActivity: hourlyActivity,
    );
  }

  Future<List<EventLog>> getTodayEvents() async {
    final logs = await loadEventLogs();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return logs.where((log) {
      final logDate = DateTime(
        log.timestamp.year,
        log.timestamp.month,
        log.timestamp.day,
      );
      return logDate.isAtSameMomentAs(today);
    }).toList();
  }

  Future<Map<String, dynamic>> getStatsForDays(int days) async {
    final logs = await loadEventLogs();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filteredLogs = logs
        .where((log) => log.timestamp.isAfter(cutoff))
        .toList();
    int autoLocks = 0, alarms = 0;
    for (final log in filteredLogs) {
      if (log.actionType == ActionType.lockScreen) autoLocks++;
      if (log.actionType == ActionType.playAlarm) alarms++;
    }
    return {
      'autoLocks': autoLocks,
      'alarms': alarms,
      'totalEvents': filteredLogs.length,
    };
  }
}

class HourlyData {
  int triggers = 0;
  int actions = 0;
}
