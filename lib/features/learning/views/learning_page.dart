import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/ai_response_banner.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../controllers/learning_controller.dart';
import '../widgets/floating_input_bar.dart';
import '../widgets/journey_complete_card.dart';
import '../widgets/learning_plan_card.dart';
import '../widgets/search_state_view.dart';
import '../widgets/shimmer_plan.dart';

class LearningPage extends StatelessWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LearningController>();
    final textController = TextEditingController();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AppScaffold(
      useSafeArea: false,
      padding: EdgeInsets.zero,
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: false,
        actions: [
          Obx(() {
            if (controller.currentPlan.value == null) {
              return const SizedBox.shrink();
            }
            return Row(
              children: [
                _ActionIconButton(
                  icon: Icons.ios_share_rounded,
                  onTap: () => controller.exportPlan(),
                  tooltip: 'Export',
                ),
                SizedBox(width: AppSpacing.sm.w),
                _ActionIconButton(
                  icon: Icons.restart_alt_rounded,
                  onTap: () => _showResetDialog(controller),
                  tooltip: 'Reset',
                  color: cs.error,
                ),
              ],
            );
          }),
          SizedBox(width: AppSpacing.md.w),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: AppSpacing.sm.h),
          Expanded(
            child: Obx(() {
              // ── Loading ──
              if (controller.isLoading.value) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(AppSpacing.lg.r),
                  child: const ShimmerPlan(),
                );
              }

              // ── Empty State ──
              if (controller.currentPlan.value == null) {
                return SearchStateView(textController: textController);
              }

              // ── Completed ──
              if (controller.isPlanCompleted) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg.r,
                    AppSpacing.lg.r,
                    AppSpacing.lg.r,
                    40.r,
                  ),
                  child: Column(
                    children: [
                      const JourneyCompleteCard(),
                      SizedBox(height: AppSpacing.xl.h),
                      LearningPlanCard(plan: controller.currentPlan.value!),
                    ],
                  ),
                );
              }

              // ── Active Plan ──
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg.r,
                  AppSpacing.sm.r,
                  AppSpacing.lg.r,
                  220.r,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LearningPlanCard(plan: controller.currentPlan.value!),
                  ],
                ),
              );
            }),
          ),
          // AI Response banner
          Obx(() => AiResponseBanner(message: controller.errorMessage.value)),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Obx(() {
        if (controller.currentPlan.value == null) {
          return const SizedBox.shrink();
        }
        return FloatingInputBar(textController: textController);
      }),
    );
  }

  void _showResetDialog(LearningController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorderRadius),
        title: const Text('Reset Plan?'),
        content: const Text(
          'This will delete your current journey and all progress.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          AppButton(
            label: 'Reset',
            onPressed: () {
              controller.clear();
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.color,
  });
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final iconColor = color ?? cs.onSurface;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdBorderRadius,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.sm.r),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.06),
            borderRadius: AppRadius.mdBorderRadius,
          ),
          child: Icon(icon, size: 20.r, color: iconColor),
        ),
      ),
    );
  }
}
