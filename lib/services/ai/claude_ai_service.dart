import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'ai_config.dart';
import 'ai_provider_enum.dart';
import 'ai_service.dart';
import 'models/ai_request.dart';
import 'models/ai_response.dart';

/// [AIService] implementation that talks to the Anthropic Messages API.
class ClaudeAIService implements AIService {
  static const String _baseUrl = 'https://api.anthropic.com/v1';
  static const String _anthropicVersion = '2023-06-01';

  final AIConfig config;
  final Dio _dio;

  ClaudeAIService({required this.config, Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.headers.addAll({
      'x-api-key': config.claudeApiKey,
      'anthropic-version': _anthropicVersion,
      'content-type': 'application/json',
    });
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 120);
  }

  @override
  AIProvider get provider => AIProvider.claude;

  // ---------------------------------------------------------------------------
  // complete
  // ---------------------------------------------------------------------------

  @override
  Future<AIResponse> complete(AIRequest request) async {
    final body = _buildBody(request);
    final response = await _dio.post<Map<String, dynamic>>(
      '/messages',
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

    final body = <String, dynamic>{
      'model': config.claudeModel,
      'max_tokens': request.maxTokens,
      'temperature': request.temperature,
      'system': request.systemPrompt,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'image',
              'source': {
                'type': 'base64',
                'media_type': mimeType,
                'data': base64Image,
              },
            },
            {
              'type': 'text',
              'text': request.userPrompt,
            },
          ],
        },
      ],
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/messages',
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
      '/messages',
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
      // A minimal request to verify connectivity and key validity.
      final response = await _dio.post<Map<String, dynamic>>(
        '/messages',
        data: {
          'model': config.claudeModel,
          'max_tokens': 1,
          'messages': [
            {'role': 'user', 'content': 'ping'},
          ],
        },
      );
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
      'model': config.claudeModel,
      'max_tokens': request.maxTokens,
      'temperature': request.temperature,
      'system': request.systemPrompt,
      'messages': [
        {
          'role': 'user',
          'content': request.userPrompt,
        },
      ],
    };
    if (stream) {
      body['stream'] = true;
    }
    return body;
  }

  AIResponse _parseResponse(Map<String, dynamic> data) {
    final contentBlocks = data['content'] as List<dynamic>;
    final text = contentBlocks
        .where((b) => b['type'] == 'text')
        .map((b) => b['text'] as String)
        .join('');

    final usage = data['usage'] as Map<String, dynamic>?;

    return AIResponse(
      content: text,
      provider: AIProvider.claude,
      promptTokens: usage?['input_tokens'] as int?,
      completionTokens: usage?['output_tokens'] as int?,
      modelUsed: data['model'] as String? ?? config.claudeModel,
    );
  }

  /// Parse a single SSE frame and return the content delta text, or null if
  /// the event does not contain a content delta.
  String? _parseSSEEvent(String raw) {
    // SSE lines: "event: <type>" and "data: <json>".
    String? eventType;
    String? dataLine;

    for (final line in raw.split('\n')) {
      if (line.startsWith('event:')) {
        eventType = line.substring('event:'.length).trim();
      } else if (line.startsWith('data:')) {
        dataLine = line.substring('data:'.length).trim();
      }
    }

    if (eventType == 'content_block_delta' && dataLine != null) {
      try {
        final json = jsonDecode(dataLine) as Map<String, dynamic>;
        final delta = json['delta'] as Map<String, dynamic>?;
        if (delta != null && delta['type'] == 'text_delta') {
          return delta['text'] as String?;
        }
      } catch (_) {
        // Malformed frame -- skip.
      }
    }
    return null;
  }
}
