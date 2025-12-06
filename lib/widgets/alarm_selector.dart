import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class AlarmSelector extends StatelessWidget {
  final bool isDark;
  final bool isMonitoring;
  final String customAlarmTitle;
  final String? customAlarmUri;
  final List<Map<String, String>> systemRingtones;
  final VoidCallback onPickAlarm;
  final Function(String uri, String title) onSelectRingtone;
  final VoidCallback onReset;

  const AlarmSelector({
    super.key,
    required this.isDark,
    required this.isMonitoring,
    required this.customAlarmTitle,
    required this.customAlarmUri,
    required this.systemRingtones,
    required this.onPickAlarm,
    required this.onSelectRingtone,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryMedium.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.music_note, color: AppColors.primaryMedium),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alarm Sound',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      customAlarmTitle,
                      style: TextStyle(
                        color: AppColors.primaryMedium.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  if (isMonitoring) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Stop monitoring to change alarm'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                    return;
                  }
                  onPickAlarm();
                },
                icon: Icon(
                  Icons.folder_open_outlined,
                  size: 18,
                  color: AppColors.primaryMedium,
                ),
                label: Text(
                  'Change',
                  style: TextStyle(color: AppColors.primaryMedium),
                ),
              ),
            ],
          ),
          if (systemRingtones.isNotEmpty) ...[
            Divider(
              height: 24,
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            Text(
              'Quick Select',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: systemRingtones.length.clamp(0, 5),
                itemBuilder: (context, index) {
                  final ringtone = systemRingtones[index];
                  final isSelected = customAlarmUri == ringtone['uri'];
                  return GestureDetector(
                    onTap: () {
                      if (isMonitoring) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Stop monitoring to change alarm',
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
                      onSelectRingtone(
                        ringtone['uri'] ?? '',
                        ringtone['title'] ?? 'Alarm',
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryMedium
                            : (isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFFF1F5F9)),
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: isDark
                                    ? const Color(0xFF475569)
                                    : const Color(0xFFE2E8F0),
                              ),
                      ),
                      child: Text(
                        ringtone['title'] ?? 'Alarm',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.grey[300] : Colors.grey[700]),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              if (isMonitoring) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Stop monitoring to change alarm'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                );
                return;
              }
              onReset();
            },
            child: Text(
              'Reset to default alarm',
              style: TextStyle(
                color: AppColors.primaryMedium,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
