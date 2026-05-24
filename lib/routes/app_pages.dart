import 'package:get/get.dart';

import '../core/util/core_binding.dart';
import '../features/dashboard/views/dashboard_page.dart';
import '../features/learning/views/learning_page.dart';
import '../features/main/main_layout.dart';
import '../features/onboarding/controllers/onboarding_controller.dart';
import '../features/onboarding/views/onboarding_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.mainLayout,
      page: () => const MainLayout(),
      binding: CoreBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      binding: BindingsBuilder(() {
        Get.put(OnboardingController());
      }),
    ),
    GetPage(name: AppRoutes.dashboard, page: () => const DashboardPage()),
    GetPage(name: AppRoutes.learning, page: () => const LearningPage()),
  ];
}
