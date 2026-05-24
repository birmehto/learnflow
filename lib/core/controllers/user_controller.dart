import 'package:get/get.dart';
import 'package:home_widget/home_widget.dart';

import '../constants/app_constants.dart';
import '../services/storage_service.dart';
import '../services/widget_ui_service.dart';
import '../util/app_logger.dart';

class UserController extends GetxController {
  final _storage = Get.find<StorageService>();
  final RxInt xp = 0.obs;
  final RxInt streak = 1.obs;
  final RxBool isDailyTaskCompleted = false.obs;
  final RxString dailyTask = ''.obs;
  final RxString userName = 'Learner'.obs;

  @override
  void onInit() {
    super.onInit();
    xp.value = _storage.read(AppConstants.keyUserXp) ?? 0;
    streak.value = _storage.read(AppConstants.keyUserStreak) ?? 1;
    userName.value = _storage.read(AppConstants.keyUserName) ?? 'Learner';
    _loadDailyTask();
  }

  Future<void> _loadDailyTask() async {
    final task = await HomeWidget.getWidgetData<String>(
      AppConstants.hwDailyTask,
      defaultValue: '',
    );
    String rawTask = task ?? '';

    while (rawTask.contains('🎉 Done: ')) {
      rawTask = rawTask.replaceFirst('🎉 Done: ', '');
    }

    dailyTask.value = rawTask;
    isDailyTaskCompleted.value =
        await HomeWidget.getWidgetData<bool>(
          AppConstants.hwDailyTaskDone,
          defaultValue: false,
        ) ??
        false;
  }

  Future<void> setDailyTask(String task) async {
    dailyTask.value = task;
    isDailyTaskCompleted.value = false;
    await HomeWidget.saveWidgetData<String>(AppConstants.hwDailyTask, task);
    await HomeWidget.saveWidgetData<bool>(AppConstants.hwDailyTaskDone, false);

    // Use enhanced widget UI service
    try {
      await WidgetUIService.to.updateWidgetUI();
    } catch (e) {
      // Fallback to basic widget update
      await _updateWidget();
    }

    AppLogger.info('Daily task set: $task');
  }

  void addXP(int amount) {
    xp.value += amount;
    _storage.write(AppConstants.keyUserXp, xp.value);
    AppLogger.info('XP added: $amount (Total: ${xp.value})');
  }

  void completeDailyTask() {
    if (!isDailyTaskCompleted.value && dailyTask.value.isNotEmpty) {
      isDailyTaskCompleted.value = true;
      addXP(50);

      // Streak Logic
      final String? lastDateStr = _storage.read(
        AppConstants.keyLastCompletedDate,
      );
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);

      if (lastDateStr != null && lastDateStr.isNotEmpty) {
        final DateTime lastDate = DateTime.parse(lastDateStr);
        final difference = today.difference(lastDate).inDays;

        if (difference == 1) {
          streak.value++;
        } else if (difference > 1) {
          streak.value = 1;
        }
      } else {
        streak.value = 1;
      }

      _storage.write(AppConstants.keyUserStreak, streak.value);
      _storage.write(
        AppConstants.keyLastCompletedDate,
        today.toIso8601String(),
      );

      HomeWidget.saveWidgetData<bool>(AppConstants.hwDailyTaskDone, true);

      // Use enhanced widget UI service
      try {
        WidgetUIService.to.updateWidgetUI();
      } catch (e) {
        // Fallback to basic widget update
        _updateWidget();
      }

      AppLogger.info('Daily task completed. Streak: ${streak.value}');
    }
  }

  Future<void> _updateWidget() async {
    await HomeWidget.saveWidgetData<int>('xp', xp.value);
    await HomeWidget.saveWidgetData<int>('streak', streak.value);
    await HomeWidget.updateWidget(
      iOSName: 'LearningWidget',
      androidName: 'LearningWidgetProvider',
    );
  }

  void setUserName(String name) {
    if (name.trim().isNotEmpty) {
      userName.value = name.trim();
      _storage.write(AppConstants.keyUserName, name.trim());
      AppLogger.info('User name updated to: ${userName.value}');
    }
  }

  Future<void> reset() async {
    xp.value = 0;
    streak.value = 1;
    dailyTask.value = '';
    userName.value = 'Learner';
    isDailyTaskCompleted.value = false;
    _storage.remove(AppConstants.keyUserXp);
    _storage.remove(AppConstants.keyUserStreak);
    _storage.remove(AppConstants.keyUserName);
    _storage.remove(AppConstants.keyLastCompletedDate);
    await HomeWidget.saveWidgetData<String>(AppConstants.hwDailyTask, '');
    await HomeWidget.saveWidgetData<bool>(AppConstants.hwDailyTaskDone, false);
    await _updateWidget();
    AppLogger.info('User data reset');
  }
}
