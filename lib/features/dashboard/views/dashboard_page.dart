import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../learning/widgets/today_focus_card.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/journey_progress_card.dart';
import '../widgets/quote_card.dart';
import '../widgets/section_header.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: false,
      padding: EdgeInsets.zero,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const DashboardAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg.w,
                vertical: AppSpacing.sm.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Motivational quote from AI plan
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Quote'),
                      SizedBox(height: AppSpacing.md.h),
                      const QuoteCard(),
                      SizedBox(height: AppSpacing.xl.h),
                    ],
                  ),

                  // Today's task hero card
                  Obx(() {
                    final hasPlan = controller.learningController.currentPlan.value != null;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasPlan) ...[
                          const SectionHeader(title: 'Today\'s Focus'),
                          SizedBox(height: AppSpacing.md.h),
                        ],
                        const TodayFocusCard(),
                        SizedBox(height: hasPlan ? AppSpacing.xl.h : AppSpacing.lg.h),
                      ],
                    );
                  }),

                  // Journey progress — tappable to navigate to Learn
                  Obx(() {
                    final hasProgress = controller.learningController.currentPlan.value != null &&
                        controller.learningController.currentPlan.value!.milestones.isNotEmpty;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasProgress) ...[
                          const SectionHeader(title: 'Journey Progress'),
                          SizedBox(height: AppSpacing.md.h),
                        ],
                        if (hasProgress)
                          const JourneyProgressCard()
                        else
                          const SizedBox.shrink(),
                        SizedBox(height: hasProgress ? 56.h : AppSpacing.lg.h),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

