import 'package:get/get.dart' hide Response;
import 'package:home_widget/home_widget.dart';

import '../../features/learning/controllers/learning_controller.dart';
import '../controllers/user_controller.dart';
import '../services/quote_service.dart';
import '../util/app_logger.dart';

/// Service for managing home widget UI and interactions
class WidgetUIService extends GetxService {
  static WidgetUIService get to => Get.find();

  /// Update widget with enhanced UI data
  Future<void> updateWidgetUI() async {
    try {
      final userController = Get.find<UserController>();

      // Save comprehensive widget data
      await HomeWidget.saveWidgetData<int>('xp', userController.xp.value);
      await HomeWidget.saveWidgetData<int>(
        'streak',
        userController.streak.value,
      );
      await HomeWidget.saveWidgetData<String>(
        'daily_task',
        userController.dailyTask.value,
      );
      await HomeWidget.saveWidgetData<bool>(
        'daily_task_done',
        userController.isDailyTaskCompleted.value,
      );

      // Enhanced UI data for responsive layouts
      await HomeWidget.saveWidgetData<String>('greeting', _getGreeting());
      await HomeWidget.saveWidgetData<String>(
        'progress_text',
        _getProgressText(userController.xp.value),
      );
      await HomeWidget.saveWidgetData<double>(
        'progress_percentage',
        _getProgressPercentage(userController.xp.value),
      );

      // Interactive button states
      await HomeWidget.saveWidgetData<bool>(
        'can_complete_task',
        userController.dailyTask.value.isNotEmpty &&
            !userController.isDailyTaskCompleted.value,
      );

      // Quest/Task data
      String taskTitle = userController.dailyTask.value;
      if (taskTitle.isEmpty) {
        taskTitle = _getFallbackQuest();
      }
      await HomeWidget.saveWidgetData<String>('quest_title', taskTitle);

      // Quote data (always available from dashboard)
      final quoteData = QuoteService.getQuote(
        planQuoteText: Get.find<LearningController>()
            .currentPlan
            .value
            ?.motivationalQuote
            .text,
        planQuoteAuthor: Get.find<LearningController>()
            .currentPlan
            .value
            ?.motivationalQuote
            .author,
      );
      await HomeWidget.saveWidgetData<String>('quote', quoteData['text']);
      await HomeWidget.saveWidgetData<String>(
        'quote_author',
        quoteData['author'],
      );

      // Update widget providers
      await HomeWidget.updateWidget(
        iOSName: 'LearningWidget',
        androidName: 'LearningWidgetProvider',
      );
      await HomeWidget.updateWidget(
        iOSName: 'QuoteWidget',
        androidName: 'QuoteWidgetProvider',
      );

      AppLogger.info('Widget UI updated successfully');
    } catch (e) {
      AppLogger.error('Error updating enhanced widget UI: $e');
    }
  }


  /// Get greeting based on time of day
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Get progress text based on XP
  String _getProgressText(int xp) {
    if (xp < 100) return 'Just Getting Started';
    if (xp < 500) return 'Making Progress';
    if (xp < 1000) return 'Learning Champion';
    if (xp < 2000) return 'Knowledge Master';
    return 'Learning Legend';
  }

  /// Get progress percentage (0.0 to 1.0)
  double _getProgressPercentage(int xp) {
    // Scale XP to percentage (max 5000 XP for 100%)
    return (xp / 5000.0).clamp(0.0, 1.0);
  }

  /// Fetch a daily quest or quote as a fallback
  String _getFallbackQuest() {
    try {
      final quoteData = QuoteService.getQuote(useFallback: true);
      return quoteData['text'] ?? 'Explore a new topic today!';
    } catch (e) {
      AppLogger.error('Error getting fallback quote for widget: $e');
    }
    return 'Master a new skill today!';
  }

  /// Handle widget button interactions
  Future<void> handleWidgetInteraction(String action) async {
    switch (action) {
      case 'complete_daily_task':
        await _handleCompleteTask();
        break;
      case 'refresh_widget':
      case 'open_learning':
      case 'open_dashboard':
        await updateWidgetUI();
        break;
      case 'open_app':
        await _handleOpenApp();
        break;
      default:
        AppLogger.info('Unknown widget action handled in service: $action');
    }
  }

  Future<void> _handleCompleteTask() async {
    try {
      final userController = Get.find<UserController>();
      userController.completeDailyTask();
      await updateWidgetUI();
      AppLogger.info('Daily task completed from widget interaction');
    } catch (e) {
      AppLogger.error('Error completing task from widget: $e');
    }
  }

  Future<void> _handleOpenApp() async {
    // This would trigger deep linking to open the app
    AppLogger.info('Open app requested from widget');
  }
}
