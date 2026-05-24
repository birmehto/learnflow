import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../../core/constants/app_constants.dart';
import '../../../core/util/app_logger.dart';
import '../../settings/controllers/settings_controller.dart';
import '../models/learning_plan_model.dart';

class AIService {
  final Dio _dio = Dio();

  Future<LearningPlan> generateLearningPlan(String topic) async {
    final settings = Get.find<SettingsController>();
    final provider = settings.selectedAiProvider.value;
    final apiKey = settings.currentApiKey;
    final modelId = settings.currentModel;

    if (apiKey.isEmpty) {
      // ignore: only_throw_errors
      throw 'Please provide an API Key for $provider in Settings.';
    }

    AppLogger.info(
      'Architecting plan using $provider ($modelId) for: "$topic"',
    );

    try {
      Response response;
      switch (provider) {
        case 'Gemini':
          response = await _generateGemini(topic, apiKey, modelId);
          break;
        case 'OpenAI':
          response = await _generateOpenAI(topic, apiKey, modelId);
          break;
        case 'DeepSeek':
          response = await _generateDeepSeek(topic, apiKey, modelId);
          break;
        default:
          // ignore: only_throw_errors
          throw 'Unsupported provider: $provider';
      }

      // ignore: only_throw_errors
      if (response.data == null) throw 'Empty response from $provider API';

      String jsonString = _parseResponse(provider, response.data, modelId);
      jsonString = _extractJson(jsonString);

      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);

      if (jsonMap['type'] == 'rejection') {
        final message =
            jsonMap['message'] ?? 'That doesn\'t look like a learning topic.';
        final suggestion = jsonMap['suggestion'] ?? '';
        // ignore: only_throw_errors
        throw '$message\n\n💡 $suggestion';
      }

      return LearningPlan.fromJson(jsonMap);
    } catch (e, stackTrace) {
      AppLogger.error('Architecture failure', e, stackTrace);
      // ignore: only_throw_errors
      throw _handleError(e, provider);
    }
  }

  Future<Response> _generateGemini(
    String topic,
    String apiKey,
    String modelId,
  ) async {
    final settings = Get.find<SettingsController>();
    final baseUrl = settings.baseUrls['Gemini']?.value ?? '';

    if (baseUrl.isEmpty) {
      // ignore: only_throw_errors
      throw 'Please provide a Base URL for Gemini in Settings.';
    }

    final url = baseUrl.contains('generateContent')
        ? '$baseUrl?key=$apiKey'
        : '$baseUrl/$modelId:generateContent?key=$apiKey';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': '${AppConstants.systemPrompt}\n\nTopic: $topic'},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.7,
      },
    };
    return await _dio.post(url, data: body);
  }

  Future<Response> _generateOpenAI(
    String topic,
    String apiKey,
    String modelId,
  ) async {
    final settings = Get.find<SettingsController>();
    final baseUrl = settings.baseUrls['OpenAI']?.value ?? '';

    if (baseUrl.isEmpty) {
      // ignore: only_throw_errors
      throw 'Please provide a Base URL for OpenAI in Settings.';
    }

    // Next-gen models like gpt-5.4-mini use the /responses endpoint
    final bool isNextGen = modelId.contains('gpt-5');
    final url = isNextGen ? '$baseUrl/responses' : '$baseUrl/chat/completions';

    final Map<String, dynamic> body;
    if (isNextGen) {
      body = {
        'model': modelId,
        'input': '${AppConstants.systemPrompt}\n\nTopic: $topic',
        'store': true,
      };
    } else {
      body = {
        'model': modelId,
        'messages': [
          {'role': 'system', 'content': AppConstants.systemPrompt},
          {'role': 'user', 'content': 'Topic: $topic'},
        ],
        'response_format': {'type': 'json_object'},
        'temperature': 0.7,
      };
    }

    return await _dio.post(
      url,
      data: body,
      options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
    );
  }

  Future<Response> _generateDeepSeek(
    String topic,
    String apiKey,
    String modelId,
  ) async {
    final settings = Get.find<SettingsController>();
    final baseUrl = settings.baseUrls['DeepSeek']?.value ?? '';

    if (baseUrl.isEmpty) {
      throw 'Please provide a Base URL for DeepSeek in Settings.';
    }

    final url = '$baseUrl/chat/completions';

    final body = {
      'model': modelId,
      'messages': [
        {'role': 'system', 'content': AppConstants.systemPrompt},
        {'role': 'user', 'content': 'Topic: $topic'},
      ],
      'stream': false,
    };

    if (modelId.contains('reasoner')) {
      body['reasoning_effort'] = 'high';
    }

    return await _dio.post(
      url,
      data: body,
      options: Options(
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  String _parseResponse(String provider, dynamic data, String modelId) {
    try {
      if (provider == 'Gemini') {
        return data['candidates'][0]['content']['parts'][0]['text'].toString();
      }

      if (provider == 'OpenAI' && modelId.contains('gpt-5')) {
        // Handle next-gen /responses structure
        return data['output']['content'].toString();
      }

      return data['choices'][0]['message']['content'].toString();
    } catch (e) {
      throw 'Failed to parse $provider response';
    }
  }

  Future<bool> testConnection() async {
    final settings = Get.find<SettingsController>();
    final provider = settings.selectedAiProvider.value;
    final apiKey = settings.currentApiKey;
    final modelId = settings.currentModel;

    AppLogger.info('Testing connection for $provider ($modelId)...');

    try {
      Response response;
      switch (provider) {
        case 'Gemini':
          response = await _generateGemini('hi', apiKey, modelId);
          break;
        case 'OpenAI':
          response = await _generateOpenAI('hi', apiKey, modelId);
          break;
        case 'DeepSeek':
          response = await _generateDeepSeek('hi', apiKey, modelId);
          break;
        default:
          throw 'Unsupported provider';
      }

      AppLogger.info('Test Successful. Status: ${response.statusCode}');

      return response.statusCode == 200;
    } catch (e) {
      AppLogger.error('Test Failed for $provider', e);
      throw _handleError(e, provider);
    }
  }

  String _extractJson(String raw) {
    String content = raw.trim();
    if (content.contains('```json')) {
      content = content.split('```json')[1].split('```')[0].trim();
    } else if (content.contains('```')) {
      content = content.split('```')[1].split('```')[0].trim();
    }

    final startIndex = content.indexOf('{');
    final endIndex = content.lastIndexOf('}');
    if (startIndex != -1 && endIndex != -1) {
      content = content.substring(startIndex, endIndex + 1);
    }

    return content;
  }

  String _handleError(dynamic e, String provider) {
    if (e is DioException) {
      AppLogger.info('--- API ERROR LOG START ---');
      AppLogger.info('Provider: $provider');
      AppLogger.info('Status Code: ${e.response?.statusCode}');
      AppLogger.info('Error Data: ${e.response?.data}');
      AppLogger.info('Request Path: ${e.requestOptions.path}');
      AppLogger.info('--- API ERROR LOG END ---');

      final status = e.response?.statusCode;
      final message =
          e.response?.data?['error']?['message'] ??
          e.response?.data?['error']?['error']?['message'] ??
          e.message;

      if (status == 401) {
        return 'Invalid $provider API Key. Please check your settings.';
      }
      if (status == 404) {
        return '$provider Model not found. Please check your model selection.';
      }
      if (status == 429) {
        return '$provider Rate limit exceeded: Please try again later.';
      }
      return '$provider Error: ${message ?? "Connection failed"}';
    }
    return e.toString();
  }
}
