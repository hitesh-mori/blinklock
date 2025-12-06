import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/threshold_selector.dart';
import '../../models/app_mode.dart';
import '../../models/custom_rule.dart';

class HomeTab extends StatefulWidget {
  final bool isMonitoring;
  final VoidCallback onStartMonitoring;
  final VoidCallback onStopMonitoring;
  final AppMode selectedMode;
  final int thresholdSeconds;
  final List<CustomRule> customRules;
  final String customAlarmTitle;
  final bool isFaceDetected;
  final bool areEyesClosed;
  final bool isScreenActive;
  final Function(int) onThresholdChanged;

  const HomeTab({
    super.key,
    required this.isMonitoring,
    required this.onStartMonitoring,
    required this.onStopMonitoring,
    required this.selectedMode,
    required this.thresholdSeconds,
    required this.customRules,
    required this.customAlarmTitle,
    required this.isFaceDetected,
    required this.areEyesClosed,
    required this.isScreenActive,
    required this.onThresholdChanged,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    if (widget.isMonitoring) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMonitoring != oldWidget.isMonitoring) {
      if (widget.isMonitoring) {
        _startTimer();
      } else {
        _stopTimer();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsed = Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsed += const Duration(seconds: 1);
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _elapsed = Duration.zero;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  String _getModeName() {
    switch (widget.selectedMode) {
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
        // Curved Header
        Container(
          decoration: BoxDecoration(
            color: AppColors.primaryMedium,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.isMonitoring
                                  ? 'Protection Active'
                                  : 'Start Protection',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'BlinkLock',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Status indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: widget.isMonitoring
                              ? Colors.white.withOpacity(0.2)
                              : Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: widget.isMonitoring
                                    ? Colors.greenAccent
                                    : Colors.white54,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.isMonitoring ? 'ON' : 'OFF',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Timer Display (Only when monitoring)
                  if (widget.isMonitoring) ...[
                    Text(
                      _formatDuration(_elapsed),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Session Duration',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Main control button inside header
                  GestureDetector(
                    onTap: widget.isMonitoring
                        ? widget.onStopMonitoring
                        : widget.onStartMonitoring,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            widget.isMonitoring
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            size: 28,
                            color: AppColors.primaryMedium,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            widget.isMonitoring
                                ? 'Stop Monitoring'
                                : 'Start Monitoring',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Content below header
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Status Indicators
                if (widget.isMonitoring) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[850] : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white10
                            : Colors.black.withOpacity(0.05),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatusIndicator(
                          context,
                          'Face',
                          !widget.isFaceDetected
                              ? Icons.help_outline
                              : (widget.areEyesClosed
                                    ? Icons.face_retouching_off
                                    : Icons.face),
                          !widget.isFaceDetected
                              ? Colors.grey
                              : (widget.isFaceDetected
                                    ? Colors.green
                                    : Colors.red),
                          !widget.isFaceDetected ? 'Unknown' : 'Detected',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey.withOpacity(0.2),
                        ),
                        _buildStatusIndicator(
                          context,
                          'Eyes',
                          !widget.isFaceDetected
                              ? Icons.help_outline
                              : (widget.areEyesClosed
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                          !widget.isFaceDetected
                              ? Colors.grey
                              : (widget.areEyesClosed
                                    ? Colors.orange
                                    : Colors.green),
                          !widget.isFaceDetected
                              ? 'Unknown'
                              : (widget.areEyesClosed ? 'Closed' : 'Open'),
                        ),
                      ],
                    ),
                  ),
                ],

                // Quick Stats
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Mode',
                        value: _getModeName(),
                        icon: Icons.layers,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Opacity(
                        opacity: widget.selectedMode == AppMode.customRules
                            ? 0.5
                            : 1.0,
                        child: StatCard(
                          label: 'Threshold',
                          value: widget.selectedMode == AppMode.customRules
                              ? 'Custom'
                              : '${widget.thresholdSeconds}s',
                          icon: Icons.timer_outlined,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Rules',
                        value:
                            '${widget.selectedMode == AppMode.customRules ? widget.customRules.where((r) => r.isEnabled).length : 0} active',
                        icon: Icons.auto_fix_high,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Opacity(
                        opacity: widget.selectedMode == AppMode.customRules
                            ? 0.5
                            : 1.0,
                        child: StatCard(
                          label: 'Alarm',
                          value: widget.selectedMode == AppMode.customRules
                              ? 'Custom'
                              : widget.customAlarmTitle,
                          icon: Icons.notifications_active_outlined,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                IgnorePointer(
                  ignoring: widget.selectedMode == AppMode.customRules,
                  child: Opacity(
                    opacity: widget.selectedMode == AppMode.customRules
                        ? 0.5
                        : 1.0,
                    child: ThresholdSelector(
                      isDark: isDark,
                      thresholdSeconds: widget.thresholdSeconds,
                      isMonitoring: widget.isMonitoring,
                      onThresholdChanged: widget.onThresholdChanged,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    String status,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
