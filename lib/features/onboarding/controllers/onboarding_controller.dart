import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/user_controller.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_routes.dart';

class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.image,
  });
  final String title;
  final String description;
  final String image;
}

class OnboardingController extends GetxController {
  final StorageService _storage = Get.find();

  final PageController pageController = PageController();
  final TextEditingController nameController = TextEditingController();

  final RxInt currentIndex = 0.obs;

  /// Strongly typed slides
  final List<OnboardingSlide> slides = const [
    OnboardingSlide(
      title: 'AI-Powered Learning',
      description:
          'Get personalized learning paths tailored to your goals. Our AI identifies the most important concepts to help you learn faster.',
      image:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&auto=format&fit=crop&q=60',
    ),
    OnboardingSlide(
      title: 'Master Skills Faster',
      description:
          'Focus on the most important concepts and accelerate your learning. Smart prioritization helps you achieve mastery in record time.',
      image:
          'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?w=800&auto=format&fit=crop&q=60',
    ),
    OnboardingSlide(
      title: 'Track & Accelerate',
      description:
          'Monitor your progress with detailed analytics and maintain your learning streak. Watch your skills grow day by day.',
      image:
          'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=800&auto=format&fit=crop&q=60',
    ),
    OnboardingSlide(
      title: 'Welcome to LearnFlow',
      description:
          'What should we call you? Your personalized learning journey starts with a name.',
      image:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&auto=format&fit=crop&q=60',
    ),
  ];

  /// Derived state
  bool get isLastPage => currentIndex.value == slides.length - 1;

  bool get isNameValid => nameController.text.trim().isNotEmpty;

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  /// Navigation logic
  void next() {
    if (!isLastPage) {
      _goToNextPage();
      return;
    }

    if (!isNameValid) {
      _showNameError();
      return;
    }

    completeOnboarding();
  }

  void _goToNextPage() {
    pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  /// UI side-effect (can later move to UI layer if needed)
  void _showNameError() {
    Get.snackbar(
      'Name Required',
      'Please enter your name to continue.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void completeOnboarding() {
    final name = nameController.text.trim();

    _storage.write(AppConstants.keyOnboardingCompleted, true);
    Get.find<UserController>().setUserName(name);

    Get.offAllNamed(AppRoutes.mainLayout);
  }

  /// Performance: preload images
  @override
  void onReady() {
    super.onReady();

    for (final slide in slides) {
      precacheImage(NetworkImage(slide.image), Get.context!);
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    nameController.dispose();
    super.onClose();
  }
}
