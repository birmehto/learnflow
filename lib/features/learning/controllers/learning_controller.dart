// ignore_for_file: use_string_buffers

import 'dart:convert';

import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/user_controller.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/util/app_logger.dart';
import '../models/learning_plan_model.dart';
import '../services/ai_service.dart';
import '../services/topics_service.dart';

class LearningController extends GetxController {
  final _storage = Get.find<StorageService>();
  final _aiService = AIService();
  final _topicsService = TopicsService();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<LearningPlan?> currentPlan = Rx<LearningPlan?>(null);
  final RxBool isLoadingTopics = false.obs;

  // Dynamic popular topics - will be fetched from API
  final RxList<String> popularTopics = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadPersistedData();
    _fetchTopics();
  }

  // Fetch topics from API
  Future<void> _fetchTopics() async {
    try {
      isLoadingTopics.value = true;
      final topics = await _topicsService.fetchEducationalTopics();
      popularTopics.assignAll(topics);
      AppLogger.info('Successfully fetched ${topics.length} dynamic topics');
    } catch (e) {
      AppLogger.error('Failed to fetch topics: $e');
      // Use fallback topics if API fails
      final fallbackTopics = await _topicsService.fetchEducationalTopics();
      popularTopics.assignAll(fallbackTopics);
    } finally {
      isLoadingTopics.value = false;
    }
  }

  void _loadPersistedData() {
    final String? planJson = _storage.read(AppConstants.keyCurrentPlan);
    if (planJson != null) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(planJson);
        currentPlan.value = LearningPlan.fromJson(jsonMap);
      } catch (e) {
        AppLogger.error('Failed to restore plan: $e');
      }
    }
  }

  Future<void> generatePlan(String topic) async {
    if (topic.trim().isEmpty || isLoading.value) return;

    try {
      AppLogger.info('Architecting high-leverage plan for: $topic');
      isLoading.value = true;
      errorMessage.value = '';

      final plan = await _aiService.generateLearningPlan(topic);
      currentPlan.value = plan;

      _savePlan();
      _syncWithWidget();
    } catch (e) {
      AppLogger.error('Generation failed: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void _savePlan() {
    if (currentPlan.value != null) {
      _storage.write(
        AppConstants.keyCurrentPlan,
        jsonEncode(currentPlan.value!.toJson()),
      );
    }
  }

  void toggleTaskCompletion(int taskNumber) {
    if (currentPlan.value == null) return;

    final index = currentPlan.value!.milestones.indexWhere(
      (t) => t.taskNumber == taskNumber,
    );
    if (index != -1) {
      currentPlan.update((plan) {
        plan!.milestones[index].isCompleted =
            !plan.milestones[index].isCompleted;
      });
      _savePlan();

      final task = currentPlan.value!.milestones[index];
      if (task.isCompleted &&
          task.taskNumber == nextAvailableTask?.taskNumber) {
        Get.find<UserController>().completeDailyTask();
      }

      _syncWithWidget();
    }
  }

  DailyTask? get nextAvailableTask {
    if (currentPlan.value == null) return null;
    return currentPlan.value!.milestones.firstWhereOrNull(
          (t) => !t.isCompleted,
        ) ??
        currentPlan.value!.milestones.last;
  }

  bool get isPlanCompleted {
    if (currentPlan.value == null || currentPlan.value!.milestones.isEmpty) {
      return false;
    }
    return currentPlan.value!.milestones.every((t) => t.isCompleted);
  }

  double get progressPercentage {
    if (currentPlan.value == null || currentPlan.value!.milestones.isEmpty) {
      return 0.0;
    }
    final completedCount = currentPlan.value!.milestones
        .where((t) => t.isCompleted)
        .length;
    return completedCount / currentPlan.value!.milestones.length;
  }

  void _syncWithWidget() {
    final task = nextAvailableTask;
    if (task != null) {
      final userController = Get.find<UserController>();
      userController.setDailyTask(task.title);
      if (task.isCompleted) {
        userController.completeDailyTask();
      }
    }
  }

  void clear() {
    currentPlan.value = null;
    errorMessage.value = '';
    _storage.remove(AppConstants.keyCurrentPlan);
    Get.find<UserController>().setDailyTask('');
    AppLogger.info('Learning plan cleared');
  }

  Future<void> generateNextLevel() async {
    if (currentPlan.value == null) return;
    final previousTopic = currentPlan.value!.topic;
    final nextTopic = 'Next level for $previousTopic';
    await generatePlan(nextTopic);
  }

  void exportPlan() {
    if (currentPlan.value == null) return;
    AppLogger.info('Exporting high-leverage plan: ${currentPlan.value!.topic}');

    final plan = currentPlan.value!;
    String content = 'Learning Path: ${plan.topic}\n\n';
    content += '${plan.description}\n\n';

    for (final task in plan.milestones) {
      content += 'Task ${task.taskNumber}: ${task.title}\n';
      content += '${task.description}\n';
      if (task.isCompleted) content += '[Completed]\n';
      content += '---\n';
    }

    // ignore: deprecated_member_use
    Share.share(content, subject: 'My Learning Path: ${plan.topic}');
  }

  // Refresh topics from API
  Future<void> refreshTopics() async {
    await _fetchTopics();
  }
}
