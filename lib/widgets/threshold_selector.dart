import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/time_utils.dart';
import 'custom_time_picker.dart';

class ThresholdSelector extends StatelessWidget {
  final bool isDark;
  final int thresholdSeconds;
  final bool isMonitoring;
  final Function(int) onThresholdChanged;

  const ThresholdSelector({
    super.key,
    required this.isDark,
    required this.thresholdSeconds,
    required this.isMonitoring,
    required this.onThresholdChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Check if current value is a standard one
    final standardValues = [3, 5, 10, 30];
    final isCustomValue = !standardValues.contains(thresholdSeconds);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Icon(
                Icons.timer_outlined,
                color: AppColors.primaryMedium,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Response Time',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              // Current value display
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryMedium.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  TimeUtils.formatTimeDisplay(thresholdSeconds),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick select options
          Row(
            children: standardValues.map((sec) {
              final isSelected = thresholdSeconds == sec && !isCustomValue;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (isMonitoring) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            'Stop monitoring to change response time',
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          margin: const EdgeInsets.all(16),
                        ),
                      );
                      return;
                    }
                    onThresholdChanged(sec);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryMedium
                          : (isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFF1F5F9)),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? null
                          : Border.all(
                              color: isDark
                                  ? const Color(0xFF475569)
                                  : const Color(0xFFE2E8F0),
                            ),
                    ),
                    child: Text(
                      '${sec}s',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.grey[400] : Colors.grey[700]),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Custom time button
          GestureDetector(
            onTap: () {
              if (isMonitoring) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Stop monitoring to change response time',
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                );
                return;
              }
              showCustomTimePicker(
                context,
                isDark: isDark,
                initialValue: thresholdSeconds,
                onTimeSelected: onThresholdChanged,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isCustomValue
                    ? AppColors.primaryMedium
                    : (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFF1F5F9)),
                borderRadius: BorderRadius.circular(12),
                border: isCustomValue
                    ? null
                    : Border.all(
                        color: isDark
                            ? const Color(0xFF475569)
                            : const Color(0xFFE2E8F0),
                        style: BorderStyle.solid,
                      ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.tune,
                    size: 18,
                    color: isCustomValue
                        ? Colors.white
                        : (isDark ? Colors.grey[400] : Colors.grey[600]),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isCustomValue
                        ? 'Custom: ${TimeUtils.formatTimeDisplay(thresholdSeconds)}'
                        : 'Set Custom Time',
                    style: TextStyle(
                      color: isCustomValue
                          ? Colors.white
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
