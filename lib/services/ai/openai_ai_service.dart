import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'ai_config.dart';
import 'ai_provider_enum.dart';
import 'ai_service.dart';
import 'models/ai_request.dart';
import 'models/ai_response.dart';

/// [AIService] implementation that talks to the OpenAI Chat Completions API.
class OpenAIAIService implements AIService {
  static const String _baseUrl = 'https://api.openai.com/v1';

  final AIConfig config;
  final Dio _dio;

  OpenAIAIService({required this.config, Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.headers.addAll({
      'Authorization': 'Bearer ${config.openaiApiKey}',
      'Content-Type': 'application/json',
    });
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 120);
  }

  @override
  AIProvider get provider => AIProvider.openai;

  // ---------------------------------------------------------------------------
  // complete
  // ---------------------------------------------------------------------------

  @override
  Future<AIResponse> complete(AIRequest request) async {
    final body = _buildBody(request);
    final response = await _dio.post<Map<String, dynamic>>(
      '/chat/completions',
      data: body,
    );
    return _parseResponse(response.data!);
  }

  // ---------------------------------------------------------------------------
  // completeWithImage
  // ---------------------------------------------------------------------------

  @override
  Future<AIResponse> completeWithImage(
    AIRequest request,
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final base64Image = base64Encode(imageBytes);
    final dataUri = 'data:$mimeType;base64,$base64Image';

    final body = <String, dynamic>{
      'model': config.openaiModel,
      'max_tokens': request.maxTokens,
      'temperature': request.temperature,
      'messages': [
        {
          'role': 'system',
          'content': request.systemPrompt,
        },
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': request.userPrompt,
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': dataUri,
              },
            },
          ],
        },
      ],
      if (request.format == AIResponseFormat.json)
        'response_format': {'type': 'json_object'},
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/chat/completions',
      data: body,
    );
    return _parseResponse(response.data!);
  }

  // ---------------------------------------------------------------------------
  // streamComplete
  // ---------------------------------------------------------------------------

  @override
  Stream<String> streamComplete(AIRequest request) async* {
    final body = _buildBody(request, stream: true);

    final response = await _dio.post<ResponseBody>(
      '/chat/completions',
      data: body,
      options: Options(responseType: ResponseType.stream),
    );

    final stream = response.data!.stream;
    String buffer = '';

    await for (final chunk in stream) {
      buffer += utf8.decode(chunk);

      // SSE events are separated by double newlines.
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

    // Flush remaining buffer.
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
      // Use the models endpoint as a lightweight health check.
      final response = await _dio.get<Map<String, dynamic>>('/models');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _buildBody(AIRequest request, {bool stream = false}) {
    final body = <String, dynamic>{
      'model': config.openaiModel,
      'max_tokens': request.maxTokens,
      'temperature': request.temperature,
      'messages': [
        {
          'role': 'system',
          'content': request.systemPrompt,
        },
        {
          'role': 'user',
          'content': request.userPrompt,
        },
      ],
      if (request.format == AIResponseFormat.json)
        'response_format': {'type': 'json_object'},
    };
    if (stream) {
      body['stream'] = true;
    }
    return body;
  }

  AIResponse _parseResponse(Map<String, dynamic> data) {
    final choices = data['choices'] as List<dynamic>;
    final message = choices[0]['message'] as Map<String, dynamic>;
    final content = message['content'] as String? ?? '';

    final usage = data['usage'] as Map<String, dynamic>?;

    return AIResponse(
      content: content,
      provider: AIProvider.openai,
      promptTokens: usage?['prompt_tokens'] as int?,
      completionTokens: usage?['completion_tokens'] as int?,
      modelUsed: data['model'] as String? ?? config.openaiModel,
    );
  }

  /// Parse a single SSE frame and return the content delta text, or null.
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
        return delta?['content'] as String?;
      } catch (_) {
        // Malformed frame -- skip.
      }
    }
    return null;
  }
}
