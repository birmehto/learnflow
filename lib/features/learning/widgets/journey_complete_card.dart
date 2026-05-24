import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_button.dart';
import '../controllers/learning_controller.dart';

class JourneyCompleteCard extends StatelessWidget {
  const JourneyCompleteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LearningController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topic = controller.currentPlan.value?.topic ?? 'this topic';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.r),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: 64.r,
            color: colorScheme.primary,
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(
            'Mastery Achieved!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'You have successfully completed your journey through $topic.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AppButton(
            label: 'GENERATE NEXT LEVEL',
            icon: Icons.trending_up_rounded,
            onPressed: () => controller.generateNextLevel(),
            width: double.infinity,
          ),
          SizedBox(height: AppSpacing.sm.h),
          AppButton(
            label: 'EXPLORE NEW TOPIC',
            type: AppButtonType.text,
            onPressed: () => controller.clear(),
            width: double.infinity,
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack).fadeIn();
  }
}

