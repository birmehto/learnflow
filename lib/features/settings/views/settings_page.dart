import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../controllers/settings_controller.dart';
import '../widgets/settings_footer.dart';
import '../widgets/settings_group.dart';
import '../widgets/settings_item.dart';
import '../widgets/theme_mode_selector.dart';
import 'ai_page.dart';
import 'notification_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final cs = Theme.of(context).colorScheme;

    return AppScaffold(
      padding: EdgeInsets.zero,
      appBar: AppBar(title: const Text('Settings'), centerTitle: false),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: AppSpacing.xs.h,
        ),
        children: [
          SettingsGroup(
            title: 'Experience',
            children: [
              SettingsItem(
                icon: Icons.auto_awesome_rounded,
                title: 'AI Learning Hub',
                subtitle: 'Manage models & configuration',
                onTap: () => Get.to(() => const AiSettingsPage()),
              ),
              SettingsItem(
                icon: Icons.notifications_active_rounded,
                title: 'Notifications',
                subtitle: 'Daily learning reminders',
                onTap: () => Get.to(() => const NotificationSettingsPage()),
              ),
              const ThemeModeSelector(),
            ],
          ),
          SettingsGroup(
            title: 'Support & Community',
            children: [
              SettingsItem(
                icon: Icons.code_rounded,
                title: 'Open Source',
                subtitle: 'View GitHub Repository',
                onTap: () => controller.launchURL(AppConstants.keyGitHubRepo),
              ),
              SettingsItem(
                icon: Icons.favorite_rounded,
                title: 'Developer',
                subtitle: '@${AppConstants.keyGitHubUser}',
                onTap: () => controller.launchURL(
                  'https://github.com/${AppConstants.keyGitHubUser}',
                ),
                showDivider: false,
              ),
            ],
          ),
          SettingsGroup(
            title: 'Management',
            children: [
              SettingsItem(
                icon: Icons.refresh_rounded,
                title: 'Reset Hub',
                subtitle: 'Wipe all data & settings',
                color: cs.error,
                onTap: () => _showResetDialog(context, controller),
                showDivider: false,
              ),
            ],
          ),
          SizedBox(height: 40.h),
          const SettingsFooter(),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  void _showResetDialog(BuildContext context, SettingsController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorderRadius),
        title: const Text('Reset Everything?'),
        content: const Text(
          'This action is irreversible. All your progress and API keys will be permanently deleted.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.reset();
              Get.back();
              Get.rawSnackbar(message: 'Hub has been reset');
            },
            child: Text(
              'Reset',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }
}
