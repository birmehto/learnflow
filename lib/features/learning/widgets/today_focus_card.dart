import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/controllers/user_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_card.dart';
import '../controllers/learning_controller.dart';

class TodayFocusCard extends StatelessWidget {
  const TodayFocusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LearningController>();
    final userController = Get.find<UserController>();
    final theme = Theme.of(context);
    final todayTask = controller.nextAvailableTask;

    if (todayTask == null) return const SizedBox.shrink();

    const cardColor = Color(0xFF4527A0);
    const cardColorLight = Color(0xFF6750A4);

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.xl,
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [cardColor, cardColorLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: cardColor.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circle background
            Positioned(
              right: -24,
              top: -24,
              child: Container(
                width: 130.r,
                height: 130.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -30,
              child: Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Task number badge
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.w,
                          vertical: AppSpacing.xs.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(AppRadius.xxl),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'TASK ${todayTask.taskNumber}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.sp,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                        size: 18.r,
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.md.h),

                  // Task title — large, bold, high contrast
                  Text(
                    todayTask.title,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: 20.sp,
                      color: Colors.white,
                      height: 1.25,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.sm.h),

                  // Description with slightly opaque white for contrast
                  Text(
                    todayTask.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.95),
                      height: 1.55,
                    ),
                  ),

                  // Resource link
                  if (todayTask.resource.url.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.md.h),
                    InkWell(
                      onTap: () async {
                        final url = Uri.tryParse(todayTask.resource.url);
                        if (url != null && url.hasScheme) {
                          await launchUrl(url);
                        } else {
                          final searchUrl = Uri.parse(
                            'https://www.google.com/search?q=${Uri.encodeComponent(todayTask.resource.url)}',
                          );
                          await launchUrl(searchUrl);
                        }
                      },
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.w,
                          vertical: AppSpacing.xs.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.link_rounded,
                              color: Colors.white,
                              size: 14.r,
                            ),
                            SizedBox(width: AppSpacing.xs.w),
                            Flexible(
                              child: Text(
                                todayTask.resource.label.toUpperCase(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                  letterSpacing: 0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: AppSpacing.lg.h),

                  // Divider
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),

                  SizedBox(height: AppSpacing.md.h),

                  // Mark as done button
                  Obx(() {
                    final isCompleted = userController.isDailyTaskCompleted.value;
                    return SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: isCompleted
                            ? null
                            : () => controller.toggleTaskCompletion(
                                  todayTask.taskNumber,
                                ),
                        icon: Icon(
                          isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          size: 18.r,
                          color: isCompleted ? Colors.white60 : cardColor,
                        ),
                        label: Text(
                          isCompleted ? 'Completed!' : 'Mark as Done',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                            color: isCompleted ? Colors.white60 : cardColor,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: isCompleted ? Colors.white.withValues(alpha: 0.15) : Colors.white,
                          disabledBackgroundColor: Colors.white.withValues(
                            alpha: 0.15,
                          ),
                          padding: EdgeInsets.symmetric(vertical: 13.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          elevation: 0,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.97, 0.97), curve: Curves.easeOut);
  }
}

