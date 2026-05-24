class AppConstants {
  static const String appName = 'LearnFlow';
  static const String appVersion = '1.0.0+1';

  // System Prompt
  static const String systemPrompt = '''
You are a world-class Learning Architect. Your task is to generate a structured, comprehensive learning plan for a given topic.
The plan must be returned in STRICT JSON format with the following structure:
{
  "title": "Topic Title",
  "description": "Short overview",
  "difficulty": "Beginner/Intermediate/Advanced",
  "estimatedTime": "X weeks",
  "modules": [
    {
      "title": "Module Title",
      "description": "Module overview",
      "lessons": [
        {
          "title": "Lesson Title",
          "content": "Brief lesson summary",
          "keyPoints": ["point 1", "point 2"],
          "resources": [{"title": "Name", "url": "URL"}]
        }
      ]
    }
  ],
  "type": "curriculum"
}
If the topic is inappropriate or impossible to teach, return:
{"type": "rejection", "message": "Reason", "suggestion": "Alternative topic"}
''';

  // Storage Keys
  static const String keyUserName = 'user_name';
  static const String keySelectedAiProvider = 'selected_ai_provider';
  static const String keyGeminiApiKey = 'gemini_key';
  static const String keyGeminiModel = 'gemini_model';
  static const String keyOpenAiApiKey = 'openai_key';
  static const String keyOpenAiModel = 'openai_model';
  static const String keyDeepSeekApiKey = 'deepseek_key';
  static const String keyDeepSeekModel = 'deepseek_model';
  static const String keyCurrentPlan = 'current_plan';
  static const String keyDailyReminderHour = 'reminder_hour';
  static const String keyDailyReminderMinute = 'reminder_minute';
  static const String keyUserXp = 'user_xp';
  static const String keyUserStreak = 'user_streak';
  static const String keyLastCompletedDate = 'last_completed_date';
  static const String keyOnboardingCompleted = 'onboarding_completed';

  // AI Providers
  static const List<String> aiProviders = ['Gemini', 'OpenAI', 'DeepSeek'];
  static const String defaultAiProvider = 'Gemini';

  // API Key Acquisition URLs
  static const Map<String, String> aiKeyUrls = {
    'Gemini': 'https://aistudio.google.com/app/apikey',
    'OpenAI': 'https://platform.openai.com/api-keys',
    'DeepSeek': 'https://platform.deepseek.com/api_keys',
  };

  // Providers with easy/generous free tiers
  static const List<String> freeTierFriendlyProviders = ['Gemini', 'DeepSeek'];

  // GitHub Info
  static const String keyGitHubRepo = 'https://github.com/neelshah/learnflow';
  static const String keyGitHubUser = 'neelshah';

  // API Defaults (Updated from USER request)
  static const String defaultGeminiKey = '';
  static const String defaultGeminiModel = 'gemini-flash-latest';

  static const String defaultOpenAiKey = '';
  static const String defaultOpenAiModel = 'gpt-5.4-mini';

  static const String defaultDeepSeekKey = '';
  static const String defaultDeepSeekModel = 'deepseek-chat';

  // HomeWidget Keys
  static const String hwDailyTask = 'daily_task';
  static const String hwDailyTaskDone = 'daily_task_done';
  static const String hwStreak = 'streak';
}
