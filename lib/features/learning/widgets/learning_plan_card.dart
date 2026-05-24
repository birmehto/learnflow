import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/status_badge.dart';
import '../controllers/learning_controller.dart';
import '../models/learning_plan_model.dart';

class LearningPlanCard extends StatefulWidget {
  const LearningPlanCard({required this.plan, super.key});
  final LearningPlan plan;

  @override
  State<LearningPlanCard> createState() => _LearningPlanCardState();
}

class _LearningPlanCardState extends State<LearningPlanCard> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LearningController>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress Bar
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${(controller.progressPercentage * 100).toInt()}% Journey Progress',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(
                        icon: Icons.bar_chart_outlined,
                        text: widget.plan.difficulty,
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  LinearProgressIndicator(
                    value: controller.progressPercentage,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    minHeight: 8.h,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),

            SizedBox(height: AppSpacing.xl.h),

            // Milestones Timeline
            Text(
              'Learning Milestones',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: AppSpacing.md.h),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.plan.milestones.length,
              itemBuilder: (context, index) {
                final task = widget.plan.milestones[index];
                return _buildTaskItem(context, controller, task);
              },
            ),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            colors: [
              colorScheme.primary,
              colorScheme.secondary,
              Colors.orange,
              Colors.pink,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskItem(
    BuildContext context,
    LearningController controller,
    DailyTask task,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isNext = task.taskNumber == controller.nextAvailableTask?.taskNumber;

    return Obx(() {
      final isCompleted =
          controller.currentPlan.value?.milestones
              .firstWhere((t) => t.taskNumber == task.taskNumber)
              .isCompleted ??
          false;

      return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md.h),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Timeline line and indicator
                  SizedBox(
                    width: 32.w,
                    child: Column(
                      children: [
                        Container(
                          width: 28.r,
                          height: 28.r,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? colorScheme.primary
                                : (isNext
                                      ? colorScheme.primary.withValues(
                                          alpha: 0.1,
                                        )
                                      : colorScheme.surfaceContainerHighest),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? colorScheme.primary
                                  : (isNext
                                        ? colorScheme.primary
                                        : colorScheme.outlineVariant),
                              width: 2,
                            ),
                            boxShadow: isNext
                                ? [
                                    BoxShadow(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16.r,
                                    color: Colors.white,
                                  )
                                : Text(
                                    '${task.taskNumber}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11.sp,
                                      color: isNext
                                          ? colorScheme.primary
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: EdgeInsets.symmetric(vertical: 4.h),
                            decoration: BoxDecoration(
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm.w),

                  // Task Card
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (!isCompleted) {
                          _confettiController.play();
                        }
                        controller.toggleTaskCompletion(task.taskNumber);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: EdgeInsets.all(AppSpacing.lg.r),
                        decoration: BoxDecoration(
                          color: isNext
                              ? colorScheme.primary.withValues(alpha: 0.03)
                              : (isCompleted
                                    ? colorScheme.surface
                                    : colorScheme.surface),
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          border: Border.all(
                            color: isNext
                                ? colorScheme.primary.withValues(alpha: 0.3)
                                : (isCompleted
                                      ? colorScheme.primary.withValues(
                                          alpha: 0.05,
                                        )
                                      : colorScheme.outlineVariant.withValues(
                                          alpha: 0.5,
                                        )),
                            width: isNext ? 1.5 : 1,
                          ),
                          boxShadow: isNext
                              ? [
                                  BoxShadow(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.05,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          decoration: isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: isCompleted
                                              ? colorScheme.onSurface
                                                    .withValues(alpha: 0.3)
                                              : colorScheme.onSurface,
                                          letterSpacing: -0.2,
                                        ),
                                  ),
                                ),
                                if (isNext)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.sm,
                                      ),
                                    ),
                                    child: Text(
                                      'NEXT',
                                      style: TextStyle(
                                        color: colorScheme.onPrimary,
                                        fontSize: 9.sp,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.sm.h),
                            Text(
                              task.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 13.sp,
                                color: isCompleted
                                    ? colorScheme.onSurface.withValues(
                                        alpha: 0.25,
                                      )
                                    : colorScheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                            if (task.estimatedMinutes > 0 ||
                                (task.resource.url.isNotEmpty)) ...[
                              SizedBox(height: AppSpacing.lg.h),
                              Row(
                                children: [
                                  if (task.estimatedMinutes > 0) ...[
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 4.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.timer_outlined,
                                            size: 12.r,
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            '${task.estimatedMinutes}m',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (task.resource.url.isNotEmpty)
                                      SizedBox(width: AppSpacing.sm.w),
                                  ],
                                  if (task.resource.url.isNotEmpty)
                                    Expanded(
                                      child: InkWell(
                                        onTap: () async {
                                          final url = Uri.tryParse(
                                            task.resource.url,
                                          );
                                          if (url != null && (url.hasScheme)) {
                                            await launchUrl(
                                              url,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          } else {
                                            final searchUrl = Uri.parse(
                                              'https://www.google.com/search?q=${Uri.encodeComponent(task.resource.url)}',
                                            );
                                            await launchUrl(
                                              searchUrl,
                                              mode: LaunchMode
                                                  .externalApplication,
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.secondary
                                                .withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.md,
                                            ),
                                            border: Border.all(
                                              color: colorScheme.secondary
                                                  .withValues(alpha: 0.1),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.link_rounded,
                                                size: 12.r,
                                                color: colorScheme.secondary,
                                              ),
                                              SizedBox(width: 4.w),
                                              Flexible(
                                                child: Text(
                                                  task.resource.label,
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: colorScheme
                                                            .secondary,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .animate(delay: Duration(milliseconds: 50 * task.taskNumber))
          .fade()
          .slideY(begin: 0.1);
    });
  }
}
