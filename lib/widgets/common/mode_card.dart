import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/mode.dart';

/// Card for displaying a mode in the modes list
class ModeCard extends StatelessWidget {
  final Mode mode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onSettingsTap;

  const ModeCard({
    super.key,
    required this.mode,
    required this.isSelected,
    required this.onTap,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? mode.accentColor.withOpacity(0.1)
            : (isDark ? AppColors.darkCard : AppColors.lightCard),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? mode.accentColor
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: mode.accentColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(mode.icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            mode.name,
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.textDark
                                  : AppColors.textLight,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: mode.accentColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mode.description ?? '',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textLightSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (mode.activeTimeRangeText != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: mode.accentColor.withOpacity(0.8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mode.activeTimeRangeText!,
                              style: TextStyle(
                                color: mode.accentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Settings button
                if (onSettingsTap != null)
                  IconButton(
                    icon: Icon(
                      Icons.tune_rounded,
                      color: isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textLightSecondary,
                    ),
                    onPressed: onSettingsTap,
                  ),

                // Chevron
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark
                      ? AppColors.textDarkSecondary
                      : AppColors.textLightSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Smaller mode chip for quick selection
class ModeChip extends StatelessWidget {
  final Mode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const ModeChip({
    super.key,
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? mode.accentColor.withOpacity(0.15)
                : (isDark ? AppColors.darkCard : AppColors.lightCard),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? mode.accentColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                mode.icon,
                size: 18,
                color: isSelected
                    ? mode.accentColor
                    : (isDark
                          ? AppColors.textDarkSecondary
                          : AppColors.textLightSecondary),
              ),
              const SizedBox(width: 8),
              Text(
                mode.name,
                style: TextStyle(
                  color: isSelected
                      ? mode.accentColor
                      : (isDark ? AppColors.textDark : AppColors.textLight),
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
