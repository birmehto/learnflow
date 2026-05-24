import 'package:get/get.dart';

import '../../features/dashboard/controllers/dashboard_controller.dart';
import '../../features/learning/controllers/learning_controller.dart';
import '../../features/settings/controllers/settings_controller.dart';
import '../controllers/user_controller.dart';

class CoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(UserController(), permanent: true);
    Get.put(SettingsController(), permanent: true);
    Get.lazyPut(() => DashboardController(), fenix: true);
    Get.lazyPut(() => LearningController(), fenix: true);
  }
}
