import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/controllers/user_controller.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/util/app_logger.dart';
import '../../../shared/widgets/app_button.dart';

class SettingsController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final userController = Get.find<UserController>();

  final selectedAiProvider = AppConstants.defaultAiProvider.obs;

  // Generic settings maps
  final apiKeys = <String, RxString>{}.obs;
  final models = <String, RxString>{}.obs;
  final baseUrls = <String, RxString>{}.obs;

  // Notifications
  final isReminderEnabled = false.obs;
  final dailyReminderHour = 9.obs;
  final dailyReminderMinute = 0.obs;

  // Theme Mode
  final themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _initSettings();
    _loadSettings();
  }

  void _initSettings() {
    for (final provider in AppConstants.aiProviders) {
      apiKeys[provider] = ''.obs;
      models[provider] = ''.obs;
      baseUrls[provider] = ''.obs;
    }
  }

  void _loadSettings() {
    String savedProvider =
        _storage.read<String>(AppConstants.keySelectedAiProvider) ??
        AppConstants.defaultAiProvider;

    if (!AppConstants.aiProviders.contains(savedProvider)) {
      savedProvider = AppConstants.defaultAiProvider;
    }
    selectedAiProvider.value = savedProvider;

    final defaultKeys = {
      'Gemini': AppConstants.defaultGeminiKey,
      'OpenAI': AppConstants.defaultOpenAiKey,
      'DeepSeek': AppConstants.defaultDeepSeekKey,
    };

    final defaultModels = {
      'Gemini': AppConstants.defaultGeminiModel,
      'OpenAI': AppConstants.defaultOpenAiModel,
      'DeepSeek': AppConstants.defaultDeepSeekModel,
    };

    final defaultUrls = {
      'Gemini': 'https://generativelanguage.googleapis.com/v1beta/models',
      'OpenAI': 'https://api.openai.com/v1',
      'DeepSeek': 'https://api.deepseek.com',
    };

    for (final provider in AppConstants.aiProviders) {
      final String? savedKey = _storage.read<String>('api_key_$provider');
      apiKeys[provider]?.value = (savedKey != null && savedKey.isNotEmpty)
          ? savedKey
          : (defaultKeys[provider] ?? '');

      final String? savedModel = _storage.read<String>('model_$provider');
      models[provider]?.value = (savedModel != null && savedModel.isNotEmpty)
          ? savedModel
          : (defaultModels[provider] ?? '');

      final String? savedUrl = _storage.read<String>('base_url_$provider');
      baseUrls[provider]?.value = (savedUrl != null && savedUrl.isNotEmpty)
          ? savedUrl
          : (defaultUrls[provider] ?? '');
    }

    // Load Notifications
    isReminderEnabled.value =
        _storage.read<bool>('is_reminder_enabled') ?? false;
    dailyReminderHour.value =
        _storage.read<int>(AppConstants.keyDailyReminderHour) ?? 9;
    dailyReminderMinute.value =
        _storage.read<int>(AppConstants.keyDailyReminderMinute) ?? 0;

    // Load Theme
    final themeIndex = _storage.read<int>('theme_mode') ?? 0;
    themeMode.value = ThemeMode.values[themeIndex];

    _syncAllNotifications();
  }

  // Getters for current selection
  String get currentApiKey => apiKeys[selectedAiProvider.value]?.value ?? '';
  String get currentModel => models[selectedAiProvider.value]?.value ?? '';
  String get currentBaseUrl => baseUrls[selectedAiProvider.value]?.value ?? '';

  // Generic Update Methods
  void updateAiProvider(String provider) {
    selectedAiProvider.value = provider;
    _storage.write(AppConstants.keySelectedAiProvider, provider);
  }

  void updateApiKey(String provider, String key) {
    apiKeys[provider]?.value = key;
    _storage.write('api_key_$provider', key);
  }

  void updateModel(String provider, String model) {
    models[provider]?.value = model;
    _storage.write('model_$provider', model);
  }

  void updateBaseUrl(String provider, String url) {
    baseUrls[provider]?.value = url;
    _storage.write('base_url_$provider', url);
  }

  // Notification Methods
  void toggleReminder(bool enabled) {
    isReminderEnabled.value = enabled;
    _storage.write('is_reminder_enabled', enabled);
    _syncAllNotifications();
  }

  void updateReminderTime(int hour, int minute) {
    dailyReminderHour.value = hour;
    dailyReminderMinute.value = minute;
    _storage.write(AppConstants.keyDailyReminderHour, hour);
    _storage.write(AppConstants.keyDailyReminderMinute, minute);
    _syncAllNotifications();
  }

  // Theme Methods
  void updateThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    _storage.write('theme_mode', mode.index);
    Get.changeThemeMode(mode);
  }

  void _syncAllNotifications() {
    final service = Get.find<NotificationService>();
    service.cancelAllNotifications();

    if (isReminderEnabled.value) {
      service.showDailyReminder(
        hour: dailyReminderHour.value,
        minute: dailyReminderMinute.value,
      );
    }
  }

  void updateUserName(String name) {
    userController.setUserName(name);
  }

  void showNameEditDialog() {
    final textController = TextEditingController(
      text: userController.userName.value,
    );
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorderRadius),
        title: const Text('Edit Name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textController,
              decoration: const InputDecoration(
                hintText: 'Enter your name',
                labelText: 'Display Name',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          AppButton(
            label: 'Save',
            onPressed: () {
              updateUserName(textController.text);
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  Future<void> launchURL(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      AppLogger.error('Could not launch $url', 'launchURL');
    }
  }

  void reset() {
    userController.reset();
    _loadSettings();
  }
}
