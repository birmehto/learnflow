import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/theme/design_tokens.dart';
import '../controllers/settings_controller.dart';

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        Obx(() {
          final isSystem = controller.themeMode.value == ThemeMode.system;

          return SwitchListTile(
            value: isSystem,
            onChanged: (value) {
              controller.updateThemeMode(
                  value ? ThemeMode.system : ThemeMode.light);
            },
            secondary: Container(
              padding: EdgeInsets.all(AppSpacing.sm.r),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.settings_suggest_rounded,
                  color: cs.primary, size: 20.r),
            ),
            title: Text(
              'Use System Theme',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
            ),
            subtitle: Text(
              'Follow device appearance',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            activeThumbColor: cs.primary,
          );
        }),
        const Divider(height: 1, indent: 56),
        Obx(() {
          final isSystem = controller.themeMode.value == ThemeMode.system;
          final isDark = controller.themeMode.value == ThemeMode.dark;

          return SwitchListTile(
            value: isDark,
            onChanged: isSystem
                ? null
                : (value) {
                    controller.updateThemeMode(
                        value ? ThemeMode.dark : ThemeMode.light);
                  },
            secondary: Container(
              padding: EdgeInsets.all(AppSpacing.sm.r),
              decoration: BoxDecoration(
                color: (isDark && !isSystem)
                    ? cs.primary.withValues(alpha: 0.1)
                    : cs.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: (isDark && !isSystem) ? cs.primary : cs.onSurfaceVariant,
                size: 20.r,
              ),
            ),
            title: Text(
              'Dark Mode',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
                color: isSystem ? cs.onSurface.withValues(alpha: 0.3) : null,
              ),
            ),
            subtitle: Text(
              isDark ? 'Dark theme active' : 'Light theme active',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            activeThumbColor: cs.primary,
          );
        }),
      ],
    );
  }
}
