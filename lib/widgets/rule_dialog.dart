import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_colors.dart';
import '../../models/custom_rule.dart';
import '../utils/time_utils.dart';
import 'custom_time_picker.dart';

void showRuleDialog(
  BuildContext context, {
  CustomRule? rule,
  required Function(CustomRule) onSave,
  required VoidCallback onCheckAccessibility,
  required Future<Map<dynamic, dynamic>?> Function() onPickRingtone,
}) {
  String name = rule?.name ?? '';
  List<String> triggers = rule?.triggers.toList() ?? ['eyes_closed'];
  String action = rule?.action ?? 'alarm';
  int threshold = rule?.thresholdSeconds ?? 5;
  String? ruleAlarmUri = rule?.alarmUri;
  String ruleAlarmTitle = rule?.alarmTitle ?? 'Default Alarm';

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    rule != null ? 'Edit Rule' : 'Create Rule',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: TextEditingController(text: name)
                      ..selection = TextSelection.fromPosition(
                        TextPosition(offset: name.length),
                      ),
                    onChanged: (v) => name = v,
                    decoration: InputDecoration(
                      labelText: 'Rule Name',
                      hintText: 'e.g., Quick Alert',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'When...',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildMultiSelectChip(
                        'Eyes close',
                        'eyes_closed',
                        triggers,
                        (v) => setModalState(() {
                          if (triggers.contains(v)) {
                            if (triggers.length > 1) triggers.remove(v);
                          } else {
                            triggers.add(v);
                          }
                        }),
                      ),
                      _buildMultiSelectChip(
                        'No face',
                        'no_face',
                        triggers,
                        (v) => setModalState(() {
                          if (triggers.contains(v)) {
                            if (triggers.length > 1) triggers.remove(v);
                          } else {
                            triggers.add(v);
                          }
                        }),
                      ),
                      _buildMultiSelectChip(
                        'No screen touch',
                        'no_touch',
                        triggers,
                        (v) => setModalState(() {
                          if (triggers.contains(v)) {
                            if (triggers.length > 1) triggers.remove(v);
                          } else {
                            triggers.add(v);
                            onCheckAccessibility();
                          }
                        }),
                      ),
                      _buildMultiSelectChip(
                        'No finger moved',
                        'no_activity',
                        triggers,
                        (v) => setModalState(() {
                          if (triggers.contains(v)) {
                            if (triggers.length > 1) triggers.remove(v);
                          } else {
                            triggers.add(v);
                            onCheckAccessibility();
                          }
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Do...',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChip(
                        'Lock',
                        'lock',
                        action,
                        (v) => setModalState(() => action = v),
                      ),
                      _buildChip(
                        'Alarm',
                        'alarm',
                        action,
                        (v) => setModalState(() => action = v),
                      ),
                      _buildChip(
                        'Vibrate',
                        'vibrate',
                        action,
                        (v) => setModalState(() => action = v),
                      ),
                      _buildChip(
                        'Notify',
                        'notification',
                        action,
                        (v) => setModalState(() => action = v),
                      ),
                    ],
                  ),

                  if (action == 'alarm') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMedium.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryMedium.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.music_note,
                            color: AppColors.primaryMedium,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ruleAlarmTitle,
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              if (await Permission.audio.request().isGranted ||
                                  await Permission.storage
                                      .request()
                                      .isGranted) {
                                try {
                                  final result = await onPickRingtone();
                                  if (result != null) {
                                    setModalState(() {
                                      ruleAlarmUri = result['uri'];
                                      ruleAlarmTitle =
                                          result['title'] ?? 'Custom Alarm';
                                    });
                                  }
                                } catch (e) {
                                  // ignore
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Storage permission required',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    margin: const EdgeInsets.all(16),
                                  ),
                                );
                              }
                            },
                            child: const Text('Change'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  Text(
                    'Response Time',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Header with current value
                        Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              color: AppColors.primaryMedium,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              TimeUtils.formatTimeDisplay(threshold),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryMedium,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {
                                showCustomTimePicker(
                                  context,
                                  isDark: isDark,
                                  initialValue: threshold,
                                  onTimeSelected: (val) {
                                    setModalState(() => threshold = val);
                                  },
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                backgroundColor: AppColors.primaryMedium
                                    .withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Change',
                                style: TextStyle(
                                  color: AppColors.primaryMedium,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Slider
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.primaryMedium,
                            inactiveTrackColor: AppColors.primaryMedium
                                .withOpacity(0.2),
                            thumbColor: AppColors.primaryMedium,
                            overlayColor: AppColors.primaryMedium.withOpacity(
                              0.1,
                            ),
                            trackHeight: 4,
                          ),
                          child: Slider(
                            value: threshold.toDouble().clamp(1.0, 60.0),
                            min: 1,
                            max: 60,
                            divisions: 59,
                            onChanged: (v) {
                              setModalState(() => threshold = v.toInt());
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryMedium,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        if (name.isEmpty) {
                          name =
                              'Rule ${DateTime.now().millisecondsSinceEpoch}';
                        }

                        final newRule = CustomRule(
                          id: rule?.id ?? const Uuid().v4(),
                          name: name,
                          trigger: triggers.first,
                          triggers: triggers,
                          action: action,
                          thresholdSeconds: threshold,
                          alarmUri: ruleAlarmUri,
                          alarmTitle: ruleAlarmTitle,
                          isEnabled: rule?.isEnabled ?? true,
                        );

                        onSave(newRule);
                        Navigator.pop(context);
                      },
                      child: Text(
                        rule != null ? 'Update Rule' : 'Create Rule',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildChip(
  String label,
  String value,
  String selected,
  Function(String) onSelect,
) {
  final isSelected = value == selected;
  return GestureDetector(
    onTap: () => onSelect(value),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryMedium : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primaryMedium : Colors.grey[400]!,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[600],
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}

Widget _buildMultiSelectChip(
  String label,
  String value,
  List<String> selectedValues,
  Function(String) onSelect,
) {
  final isSelected = selectedValues.contains(value);
  return GestureDetector(
    onTap: () => onSelect(value),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryMedium : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AppColors.primaryMedium : Colors.grey[400]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSelected) ...[
            const Icon(Icons.check, size: 16, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
