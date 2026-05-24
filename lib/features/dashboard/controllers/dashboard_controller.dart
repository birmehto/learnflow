import 'package:get/get.dart';

import '../../../core/controllers/user_controller.dart';
import '../../learning/controllers/learning_controller.dart';

class DashboardController extends GetxController {
  final userController = Get.find<UserController>();
  final learningController = Get.find<LearningController>();

  RxDouble get dailyProgress => RxDouble(learningController.progressPercentage);
  RxInt get xp => userController.xp;
  RxInt get streak => userController.streak;

  String get quote =>
      learningController.currentPlan.value?.motivationalQuote.text ??
      'The expert in anything was once a beginner.';

  // Real stats
  int get totalXP => userController.xp.value;
  int get currentStreak => userController.streak.value;
}
