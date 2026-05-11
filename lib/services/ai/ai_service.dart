import 'dart:typed_data';

import 'ai_provider_enum.dart';
import 'models/ai_request.dart';
import 'models/ai_response.dart';

/// Provider-agnostic contract for AI completions.
///
/// Every backend (Claude, OpenAI, future providers) implements this interface
/// so the rest of the app never depends on a specific vendor.
abstract class AIService {
  /// Run a standard text completion.
  Future<AIResponse> complete(AIRequest request);

  /// Run a completion that includes an image (e.g. a food photo).
  ///
  /// [imageBytes] is the raw image data; [mimeType] defaults to JPEG.
  Future<AIResponse> completeWithImage(
    AIRequest request,
    Uint8List imageBytes, {
    String mimeType = 'image/jpeg',
  });

  /// Stream a completion token-by-token. Each emitted string is a content
  /// delta (partial text). Useful for chat-style UIs.
  Stream<String> streamComplete(AIRequest request);

  /// Which backend this service instance talks to.
  AIProvider get provider;

  /// Quick health-check: returns true if the provider endpoint is reachable
  /// and the API key appears valid.
  Future<bool> isAvailable();
}
