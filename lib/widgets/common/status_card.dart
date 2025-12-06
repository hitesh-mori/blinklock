import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Large status card for the home screen
class StatusCard extends StatelessWidget {
  final bool isActive;
  final String modeName;
  final String? activeTimeRange;
  final VoidCallback onToggle;
  final bool isLoading;

  const StatusCard({
    super.key,
    required this.isActive,
    required this.modeName,
    this.activeTimeRange,
    required this.onToggle,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primaryMedium
            : (isDark ? AppColors.darkCard : AppColors.lightCard),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          // Status Icon
          _buildStatusIcon(isDark),
          const SizedBox(height: 20),

          // Status Text
          Text(
            isActive ? 'PROTECTION ACTIVE' : 'PROTECTION OFF',
            style: TextStyle(
              color: isActive
                  ? Colors.white.withOpacity(0.9)
                  : (isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),

          // Mode Name
          Text(
            modeName,
            style: TextStyle(
              color: isActive
                  ? Colors.white
                  : (isDark ? AppColors.textDark : AppColors.textLight),
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),

          // Active Time Range
          if (activeTimeRange != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: (isActive ? Colors.white : AppColors.primaryMedium)
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: isActive
                        ? Colors.white.withOpacity(0.8)
                        : AppColors.primaryMedium,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    activeTimeRange!,
                    style: TextStyle(
                      color: isActive
                          ? Colors.white.withOpacity(0.9)
                          : AppColors.primaryMedium,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Toggle Button
          _buildToggleButton(isDark, theme),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(bool isDark) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? Colors.white.withOpacity(0.2)
            : (isDark ? AppColors.darkElevated : AppColors.lightCard),
      ),
      child: Icon(
        isActive ? Icons.shield_rounded : Icons.shield_outlined,
        size: 40,
        color: isActive
            ? Colors.white
            : (isDark
                  ? AppColors.textDarkSecondary
                  : AppColors.textLightSecondary),
      ),
    );
  }

  Widget _buildToggleButton(bool isDark, ThemeData theme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onToggle,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          decoration: BoxDecoration(
            color: isActive
                ? Colors.white.withOpacity(0.2)
                : AppColors.primaryMedium,
            borderRadius: BorderRadius.circular(16),
            border: isActive
                ? Border.all(color: Colors.white.withOpacity(0.3))
                : null,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isActive ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isActive ? 'Stop Protection' : 'Start Protection',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
