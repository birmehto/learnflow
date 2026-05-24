import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';

import 'core/controllers/user_controller.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/widget_ui_service.dart';
import 'core/theme/app_theme.dart';
import 'core/util/app_logger.dart';
import 'features/settings/controllers/settings_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => NotificationService().init());
  Get.put(WidgetUIService());
  Get.put(UserController());
  Get.put(SettingsController());
  HomeWidget.registerInteractivityCallback(interactiveCallback);

  // Set default reminder
  Get.find<NotificationService>().showDailyReminder(hour: 9, minute: 0);

  runApp(const LearningApp());
}

@pragma('vm:entry-point')
Future<void> interactiveCallback(Uri? uri) async {
  if (uri == null) return;

  try {
    final action = uri.queryParameters['action'];
    if (action == null) return;

    // Initialize required services for background execution
    WidgetsFlutterBinding.ensureInitialized();
    await GetStorage.init();
    await Get.putAsync(() => StorageService().init());
    Get.put(UserController());
    final widgetService = Get.put(WidgetUIService());

    // Delegate action to the service
    await widgetService.handleWidgetInteraction(action);
    AppLogger.info('Widget interaction handled: $action');
  } catch (e) {
    AppLogger.error('Error in widget interactive callback: $e');
  }
}

class LearningApp extends StatelessWidget {
  const LearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final bool isOnboardingCompleted =
        storage.read<bool>('onboarding_completed') ?? false;

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return Obx(() {
          return GetMaterialApp(
            title: 'AI Learning Hub',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: Get.find<SettingsController>().themeMode.value,
            initialRoute: isOnboardingCompleted
                ? AppRoutes.mainLayout
                : AppRoutes.onboarding,
            getPages: AppPages.pages,
            debugShowCheckedModeBanner: false,
          );
        });
      },
    );
  }
}
