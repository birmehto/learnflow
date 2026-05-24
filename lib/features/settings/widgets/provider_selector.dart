import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_card.dart';
import '../controllers/settings_controller.dart';

class ProviderSelector extends StatelessWidget {
  const ProviderSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SettingsController>();
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 115.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AppConstants.aiProviders.length,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
        separatorBuilder: (context, index) => SizedBox(width: AppSpacing.md.w),
        itemBuilder: (context, index) {
          final provider = AppConstants.aiProviders[index];
          return Obx(() {
            final isSelected = controller.selectedAiProvider.value == provider;
            final hasKey =
                controller.apiKeys[provider]?.value.isNotEmpty ?? false;

            return GestureDetector(
              onTap: () => controller.updateAiProvider(provider),
              child: AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: 110.w,
                      child: AppCard(
                        color: isSelected
                            ? cs.primaryContainer
                            : cs.surfaceContainerHigh,
                        borderRadius: AppRadius.xl,
                        padding:
                            EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getIconForProvider(provider),
                              color: isSelected
                                  ? cs.onPrimaryContainer
                                  : cs.primary,
                              size: 26.r,
                            ),
                            SizedBox(height: AppSpacing.sm.h),
                            Text(
                              provider,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? cs.onPrimaryContainer
                                    : cs.onSurface,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasKey)
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: BoxDecoration(
                            color: isSelected ? cs.onPrimaryContainer : cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 10.r,
                            color: isSelected ? cs.primaryContainer : Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  IconData _getIconForProvider(String provider) {
    switch (provider) {
      case 'Gemini':
        return Icons.auto_awesome_rounded;
      case 'OpenAI':
        return Icons.bolt_rounded;
      case 'DeepSeek':
        return Icons.waves_rounded;
      default:
        return Icons.api_rounded;
    }
  }
}
