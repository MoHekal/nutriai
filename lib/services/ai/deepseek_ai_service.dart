import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'ai_config.dart';
import 'ai_provider_enum.dart';
import 'ai_service.dart';
import 'models/ai_request.dart';
import 'models/ai_response.dart';

/// [AIService] implementation for DeepSeek R1 (reasoning model).
///
/// DeepSeek uses an OpenAI-compatible API at https://api.deepseek.com.
/// The R1 model (`deepseek-reasoner`) returns chain-of-thought reasoning
/// in `reasoning_content` before producing the final answer in `content`.
///
/// **Important:** DeepSeek R1 is a text-only model — it does not support
/// image input. [completeWithImage] encodes the image context as a detailed
/// text description prompt instead. For native vision, switch to a vision-
/// capable model or provider.
class DeepSeekAIService implements AIService {
  final AIConfig config;
  final Dio _dio;

  DeepSeekAIService({required this.config, Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options.baseUrl = config.deepseekBaseUrl;
    _dio.options.headers['Content-Type'] = 'application/json';
    // Only set Authorization if an API key is provided (not needed for local Ollama)
    if (config.deepseekApiKey.isNotEmpty &&
        !config.deepseekApiKey.contains('your-')) {
      _dio.options.headers['Authorization'] =
          'Bearer ${config.deepseekApiKey}';
    }
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 300);
  }

  @override
  AIProvider get provider => AIProvider.deepseek;

  // ---------------------------------------------------------------------------
  // complete
  // ---------------------------------------------------------------------------

  @override
  Future<AIResponse> complete(AIRequest request) async {
    final body = _buildBody(request);
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/chat/completions',
      data: body,
    );
    return _parseResponse(response.data!);
  }

  // ---------------------------------------------------------------------------
  // completeWithImage
  // ---------------------------------------------------------------------------

  /// Two-stage pipeline: LLaVA (local vision model) describes the food in
  /// the photo, then DeepSeek R1 analyzes the nutrition from that description.
  ///
  /// Requires Ollama running locally with `llava:7b` pulled.
  @override
  Future<AIResponse> completeWithImage(
    AIRequest request,
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    // Stage 1: Send image to LLaVA for food identification
    final base64Image = base64Encode(imageBytes);
    final visionModel = config.deepseekBaseUrl.contains('localhost')
        ? 'llava:7b'
        : 'llava:7b'; // Always use local LLaVA for vision

    final visionResponse = await _dio.post<Map<String, dynamic>>(
      '/api/chat',
      data: {
        'model': visionModel,
        'messages': [
          {
            'role': 'user',
            'content':
                'You are a food identification expert. Look at this meal photo and list every food item you can see. '
                'For each item, estimate the portion size in grams or common units (e.g., "1 slice", "200g"). '
                'Be specific about preparation method (grilled, fried, steamed, etc). '
                'Format: one item per line, like "2 scrambled eggs (~120g)" or "1 slice whole wheat toast (~30g)".',
            'images': [base64Image],
          },
        ],
        'stream': false,
      },
    );

    final visionData = visionResponse.data!;
    final foodDescription =
        (visionData['message'] as Map<String, dynamic>?)?['content'] as String? ??
            'Unable to identify foods in the image.';

    // Stage 2: Send the food description to DeepSeek R1 for nutrition analysis
    final nutritionPrompt = '''
${request.userPrompt}

The following foods were identified from a meal photo by a vision model:

$foodDescription

Based on this identification, analyze the nutritional content of each food item.''';

    final textRequest = AIRequest(
      systemPrompt: request.systemPrompt,
      userPrompt: nutritionPrompt,
      temperature: request.temperature,
      maxTokens: request.maxTokens,
      format: request.format,
    );

    final nutritionResponse = await complete(textRequest);

    // Return combined result with vision description in reasoning
    return AIResponse(
      content: nutritionResponse.content,
      provider: AIProvider.deepseek,
      promptTokens: nutritionResponse.promptTokens,
      completionTokens: nutritionResponse.completionTokens,
      modelUsed: '${visionModel}+${config.deepseekModel}',
      reasoningContent:
          'Vision (LLaVA): $foodDescription\n\n${nutritionResponse.reasoningContent ?? ''}',
    );
  }

  // ---------------------------------------------------------------------------
  // streamComplete
  // ---------------------------------------------------------------------------

  @override
  Stream<String> streamComplete(AIRequest request) async* {
    final body = _buildBody(request, stream: true);

    final response = await _dio.post<ResponseBody>(
      '/v1/chat/completions',
      data: body,
      options: Options(responseType: ResponseType.stream),
    );

    final stream = response.data!.stream;
    String buffer = '';

    await for (final chunk in stream) {
      buffer += utf8.decode(chunk);

      while (buffer.contains('\n\n')) {
        final idx = buffer.indexOf('\n\n');
        final rawEvent = buffer.substring(0, idx);
        buffer = buffer.substring(idx + 2);

        final text = _parseSSEEvent(rawEvent);
        if (text != null) {
          yield text;
        }
      }
    }

    if (buffer.trim().isNotEmpty) {
      final text = _parseSSEEvent(buffer);
      if (text != null) {
        yield text;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // isAvailable
  // ---------------------------------------------------------------------------

  @override
  Future<bool> isAvailable() async {
    try {
      // Works with both Ollama (/v1/models) and DeepSeek API
      final response = await _dio.get<dynamic>('/v1/models');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _buildBody(AIRequest request, {bool stream = false}) {
    // DeepSeek R1 (deepseek-reasoner) does not support system messages,
    // temperature, top_p, or JSON response_format.
    // We prepend the system prompt to the user message instead.
    final isReasoner = config.deepseekModel.contains('reasoner');

    final messages = <Map<String, dynamic>>[];

    if (isReasoner) {
      // R1: no system role allowed — merge into user message
      messages.add({
        'role': 'user',
        'content':
            '${request.systemPrompt}\n\n---\n\n${request.userPrompt}',
      });
    } else {
      // deepseek-chat or other models support system messages
      messages.add({
        'role': 'system',
        'content': request.systemPrompt,
      });
      messages.add({
        'role': 'user',
        'content': request.userPrompt,
      });
    }

    final body = <String, dynamic>{
      'model': config.deepseekModel,
      'max_tokens': request.maxTokens,
      'messages': messages,
    };

    // R1 doesn't support temperature or response_format
    if (!isReasoner) {
      body['temperature'] = request.temperature;
      if (request.format == AIResponseFormat.json) {
        body['response_format'] = {'type': 'json_object'};
      }
    }

    if (stream) {
      body['stream'] = true;
    }

    return body;
  }

  AIResponse _parseResponse(Map<String, dynamic> data) {
    final choices = data['choices'] as List<dynamic>;
    final message = choices[0]['message'] as Map<String, dynamic>;

    // R1 returns reasoning in 'reasoning_content' and final answer in 'content'
    final content = message['content'] as String? ?? '';
    final reasoningContent = message['reasoning_content'] as String?;

    final usage = data['usage'] as Map<String, dynamic>?;

    return AIResponse(
      content: content,
      provider: AIProvider.deepseek,
      promptTokens: usage?['prompt_tokens'] as int?,
      completionTokens: usage?['completion_tokens'] as int?,
      modelUsed: data['model'] as String? ?? config.deepseekModel,
      reasoningContent: reasoningContent,
    );
  }

  String? _parseSSEEvent(String raw) {
    for (final line in raw.split('\n')) {
      if (!line.startsWith('data:')) continue;

      final payload = line.substring('data:'.length).trim();
      if (payload == '[DONE]') return null;

      try {
        final json = jsonDecode(payload) as Map<String, dynamic>;
        final choices = json['choices'] as List<dynamic>?;
        if (choices == null || choices.isEmpty) return null;

        final delta = choices[0]['delta'] as Map<String, dynamic>?;
        // Prefer content over reasoning_content for streamed output
        return delta?['content'] as String?;
      } catch (_) {
        // Malformed frame — skip.
      }
    }
    return null;
  }
}
