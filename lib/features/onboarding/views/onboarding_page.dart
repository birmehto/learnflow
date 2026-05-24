import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingPage extends GetView<OnboardingController> {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: theme.colorScheme.surface,
      body: PageView.builder(
        controller: controller.pageController,
        onPageChanged: controller.onPageChanged,
        itemCount: controller.slides.length,
        itemBuilder: (_, index) {
          return _SlideView(slide: controller.slides[index], index: index);
        },
      ),
    );
  }
}

class _SlideView extends GetView<OnboardingController> {
  const _SlideView({required this.slide, required this.index});
  final OnboardingSlide slide;
  final int index;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final isLast = index == controller.slides.length - 1;

    return Stack(
      children: [
        /// Background
        Positioned.fill(child: Image.network(slide.image, fit: BoxFit.cover)),

        /// Overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.7),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),

        /// Skip
        Positioned(
          top: 60.h,
          right: 20.w,
          child: AppButton(
            label: 'Skip',
            type: AppButtonType.text,
            onPressed: controller.completeOnboarding,
          ),
        ),

        /// Bottom Content
        Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: _ContentCard(slide: slide, isLast: isLast),
          ),
        ),
      ],
    );
  }
}

class _ContentCard extends GetView<OnboardingController> {
  const _ContentCard({required this.slide, required this.isLast});
  final OnboardingSlide slide;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 20.h),
      color: theme.colorScheme.surface.withValues(alpha: 0.94),
      borderRadius: 28.r,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Handle
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          /// Title
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn().slideY(begin: 0.3),

          SizedBox(height: 12.h),

          /// Description
          Text(
            slide.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 15.sp,
              height: 1.6,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ).animate().fadeIn(delay: 200.ms),

          SizedBox(height: 20.h),

          if (isLast) const _NameField(),

          SizedBox(height: 20.h),

          const _BottomNav(),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }
}

class _NameField extends GetView<OnboardingController> {
  const _NameField();

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller.nameController,
      hintText: 'Enter your name',
      prefixIcon: const Icon(Icons.person_outline),
    ).animate().fadeIn(delay: 300.ms);
  }
}

class _BottomNav extends GetView<OnboardingController> {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        /// Indicators
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(controller.slides.length, (i) {
              final active = controller.currentIndex.value == i;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                width: active ? 20.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: active
                      ? theme.colorScheme.primary
                      : theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ),

        SizedBox(height: 20.h),

        /// CTA
        Obx(
          () => AppButton(
            label: controller.isLastPage ? 'Get Started' : 'Continue',
            onPressed: controller.next,
            width: double.infinity,
          ),
        ),
      ],
    );
  }
}
