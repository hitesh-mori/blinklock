import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../models/custom_rule.dart';
import '../utils/rule_utils.dart';

class RuleCard extends StatelessWidget {
  final CustomRule rule;
  final bool isDark;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RuleCard({
    super.key,
    required this.rule,
    required this.isDark,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildCardActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = rule.isEnabled;
    final themeColor = AppColors.primaryMedium;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEnabled
              ? themeColor.withOpacity(0.25)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          width: isEnabled ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          children: [
            // Main content area
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon with gradient background
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isEnabled
                            ? [
                                themeColor.withOpacity(0.2),
                                themeColor.withOpacity(0.1),
                              ]
                            : [
                                Colors.grey.withOpacity(0.15),
                                Colors.grey.withOpacity(0.08),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      RuleUtils.getActionIcon(rule.action),
                      color: isEnabled ? themeColor : Colors.grey[500],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Text content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rule name with status indicator
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                rule.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isEnabled
                                      ? (isDark ? Colors.white : Colors.black87)
                                      : Colors.grey[500],
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isEnabled)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: themeColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'ACTIVE',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: themeColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Trigger info with icon
                        Row(
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${rule.triggers.map(RuleUtils.getTriggerName).join(", ")} • ${rule.thresholdSeconds}s',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Action badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: themeColor.withOpacity(
                              isEnabled ? 0.12 : 0.06,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                RuleUtils.getActionIcon(rule.action),
                                size: 12,
                                color: isEnabled
                                    ? themeColor
                                    : Colors.grey[500],
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${RuleUtils.getActionName(rule.action)}${rule.action == 'alarm' && rule.alarmTitle != null ? ' (${rule.alarmTitle})' : ''}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isEnabled
                                      ? themeColor
                                      : Colors.grey[500],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom action bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.03)
                    : Colors.grey.withOpacity(0.04),
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                    width: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Toggle switch with label
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          height: 28,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Switch(
                              value: rule.isEnabled,
                              onChanged: onToggle,
                              activeColor: themeColor,
                              activeTrackColor: themeColor.withOpacity(0.35),
                              inactiveThumbColor: Colors.grey[400],
                              inactiveTrackColor: isDark
                                  ? Colors.grey[700]!.withOpacity(0.4)
                                  : Colors.grey[300]!.withOpacity(0.6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isEnabled ? 'Enabled' : 'Disabled',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isEnabled ? themeColor : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Action buttons
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _buildCardActionButton(
                          icon: Icons.edit_rounded,
                          color: themeColor.withOpacity(0.7),
                          onTap: onEdit,
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: isDark ? Colors.grey[700] : Colors.grey[300],
                        ),
                        _buildCardActionButton(
                          icon: Icons.delete_rounded,
                          color: Colors.red[400]!,
                          onTap: onDelete,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
