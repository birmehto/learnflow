import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../learning/services/ai_service.dart';
import '../controllers/settings_controller.dart';
import '../widgets/ai_config_field.dart';
import '../widgets/ai_security_footer.dart';
import '../widgets/provider_selector.dart';

class AiSettingsPage extends StatelessWidget {
  const AiSettingsPage({super.key});

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
        ),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgBorderRadius),
        margin: EdgeInsets.all(AppSpacing.md.r),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final theme = Theme.of(context);

    return AppScaffold(
      appBar: AppBar(title: const Text('AI Configuration')),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const AiHeroHeader(),
            // SizedBox(height: AppSpacing.xl.h),
            _buildSectionLabel(theme, 'AI PROVIDER'),
            SizedBox(height: AppSpacing.md.h),
            const ProviderSelector(),
            SizedBox(height: AppSpacing.md.h),
            _buildSectionLabel(theme, 'CONFIGURATION'),
            SizedBox(height: AppSpacing.md.h),
            _buildConfigurationForm(context, theme, controller),
            SizedBox(height: AppSpacing.xl.h),
            AppButton(
              label: 'VERIFY CONNECTION',
              icon: Icons.offline_bolt_rounded,
              width: double.infinity,
              onPressed: () async {
                _showLoading(context);
                try {
                  final success = await AIService().testConnection();
                  if (context.mounted) Navigator.pop(context);
                  if (success && context.mounted) {
                    _showSnackBar(context, 'Connection Verified Successfully!');
                  }
                } catch (e) {
                  if (context.mounted) Navigator.pop(context);
                  if (context.mounted) {
                    _showSnackBar(context, e.toString(), isError: true);
                  }
                }
              },
            ),
            SizedBox(height: AppSpacing.lg.h),
            const AiSecurityFooter(),
            SizedBox(height: AppSpacing.xl.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(ThemeData theme, String label) {
    return Text(
      label,
      style: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.8,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
      ),
    );
  }

  Widget _buildConfigurationForm(
    BuildContext context,
    ThemeData theme,
    SettingsController controller,
  ) {
    return Obx(() {
      final provider = controller.selectedAiProvider.value;
      return Column(
        children: [
          AiConfigField(
            label: 'API Key',
            hint: 'Paste your secret key',
            icon: Icons.key_rounded,
            textController: TextEditingController(
              text: controller.apiKeys[provider]?.value,
            ),
            obscure: true,
            trailing: TextButton(
              onPressed: () => _launchUrl(AppConstants.aiKeyUrls[provider]),
              child: const Text('Get Key'),
            ),
            onChanged: (val) => controller.apiKeys[provider]?.value = val,
            onSave: (val) => controller.updateApiKey(provider, val),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AiConfigField(
            label: 'Model ID',
            hint: 'e.g. gpt-4o',
            icon: Icons.psychology_rounded,
            textController: TextEditingController(
              text: controller.models[provider]?.value,
            ),
            onChanged: (val) => controller.models[provider]?.value = val,
            onSave: (val) => controller.updateModel(provider, val),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AiConfigField(
            label: 'Base URL',
            hint: 'https://api.openai.com/v1',
            icon: Icons.lan_rounded,
            textController: TextEditingController(
              text: controller.baseUrls[provider]?.value,
            ),
            onChanged: (val) => controller.baseUrls[provider]?.value = val,
            onSave: (val) => controller.updateBaseUrl(provider, val),
          ),
        ],
      );
    });
  }

  void _showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: AppCard(
          padding: EdgeInsets.all(AppSpacing.xl.r),
          child: const CircularProgressIndicator(strokeWidth: 4),
        ),
      ),
    );
  }

  void _launchUrl(String? url) {
    if (url != null) launchUrl(Uri.parse(url));
  }
}
