import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/learning_controller.dart';

class SearchStateView extends StatelessWidget {
  const SearchStateView({required this.textController, super.key});
  final TextEditingController textController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = Get.find<LearningController>();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg.w,
        vertical: AppSpacing.xxl.h,
      ),
      child: Column(
        children: [
          // Hero Illustration / Icon
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                    width: 140.r,
                    height: 140.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.1),
                          colorScheme.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  )
                  .animate(onPlay: (a) => a.repeat(reverse: true))
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.2, 1.2),
                    duration: 2000.ms,
                  ),
              Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 38.r,
                  color: colorScheme.primary,
                ),
              ).animate().shimmer(duration: 2000.ms, delay: 1000.ms),
            ],
          ),

          SizedBox(height: AppSpacing.xl.h),

          Text(
            'What do you want\nto master today?',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 32.sp,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -1,
              color: colorScheme.onSurface,
            ),
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),

          SizedBox(height: AppSpacing.lg.h),

          AppTextField(
                controller: textController,
                hintText: 'e.g. Machine Learning, Cooking...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colorScheme.primary,
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    controller.generatePlan(value);
                    textController.clear();
                  }
                },
              )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms)
              .slideY(begin: 0.1),

          SizedBox(height: AppSpacing.md.h),

          SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (textController.text.isNotEmpty) {
                      controller.generatePlan(textController.text);
                      textController.clear();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 18.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bolt_rounded, size: 20.r),
                      SizedBox(width: AppSpacing.sm.w),
                      Text(
                        'Generate Path',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .animate()
              .fadeIn(delay: 600.ms, duration: 600.ms)
              .slideY(begin: 0.1),

          SizedBox(height: 48.h),

          // Trending Section Header
          Row(
            children: [
              Text(
                'TRENDING TOPICS',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface.withValues(alpha: 0.4),
                  letterSpacing: 1.5,
                  fontSize: 12.sp,
                ),
              ),
              const Spacer(),
              Obx(
                () => controller.isLoadingTopics.value
                    ? SizedBox(
                        width: 16.r,
                        height: 16.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.primary,
                          ),
                        ),
                      )
                    : IconButton(
                        onPressed: () => controller.refreshTopics(),
                        icon: Icon(Icons.refresh_rounded, size: 18.r),
                        color: colorScheme.primary.withValues(alpha: 0.6),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
              ),
            ],
          ).animate().fadeIn(delay: 800.ms),

          SizedBox(height: AppSpacing.md.h),

          // Trending Topics Chips
          Obx(() {
            if (controller.isLoadingTopics.value &&
                controller.popularTopics.isEmpty) {
              return _buildLoadingTopics(colorScheme, theme);
            }

            if (controller.popularTopics.isEmpty) {
              return _buildErrorTopics(colorScheme, theme, controller);
            }

            return Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: controller.popularTopics
                  .take(12)
                  .map(
                    (topic) =>
                        _buildTopicChip(topic, colorScheme, theme, controller),
                  )
                  .toList(),
            ).animate().fadeIn(delay: 1000.ms);
          }),
        ],
      ),
    ).animate().fade().slideY(begin: 0.05);
  }

  Widget _buildTopicChip(
    String topic,
    ColorScheme cs,
    ThemeData theme,
    LearningController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        color: cs.surfaceContainerLow.withValues(alpha: 0.5),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => controller.generatePlan(topic),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Text(
              topic,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingTopics(ColorScheme cs, ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: cs.surfaceContainerLow,
      highlightColor: cs.surfaceContainerHigh,
      child: Wrap(
        spacing: 10.w,
        runSpacing: 10.h,
        children: List.generate(
          6,
          (index) => Container(
            width: 100.w + (index * 10),
            height: 38.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorTopics(
    ColorScheme cs,
    ThemeData theme,
    LearningController controller,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.r),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.error.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, color: cs.error, size: 32.r),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'Failed to load trending topics',
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.error),
          ),
          TextButton(
            onPressed: () => controller.refreshTopics(),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
