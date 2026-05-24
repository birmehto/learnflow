import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/services/quote_service.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_card.dart';
import '../controllers/dashboard_controller.dart';

class QuoteCard extends GetView<DashboardController> {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final controller = Get.find<DashboardController>();
    final plan = controller.learningController.currentPlan.value;

    final quoteData = QuoteService.getQuote(
      planQuoteText: plan?.motivationalQuote.text,
      planQuoteAuthor: plan?.motivationalQuote.author,
      useFallback: !QuoteService.hasValidQuote(plan?.motivationalQuote.text),
    );

    final quote = quoteData['text']!;
    final author = quoteData['author']!;

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.xl,
      color: cs.surfaceContainerLow.withValues(alpha: 0.5),
      child: Stack(
        children: [
          // Decorative Quote Icon in background
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              Icons.format_quote_rounded,
              color: cs.primary.withValues(alpha: 0.05),
              size: 100.r,
            ),
          ),

          Padding(
            padding: EdgeInsets.all(AppSpacing.lg.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(AppSpacing.xs.r),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.format_quote_rounded, color: cs.primary, size: 16.r),
                ),
                SizedBox(height: AppSpacing.md.h),
                Text(
                  quote,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: cs.onSurface.withValues(alpha: 0.9),
                    height: 1.6,
                    fontSize: 15.sp,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: AppSpacing.md.h),
                Row(
                  children: [
                    Container(
                      width: 24.w,
                      height: 1,
                      color: cs.primary.withValues(alpha: 0.3),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    Text(
                      author.toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                        letterSpacing: 1.2,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
  }
}

