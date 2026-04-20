import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../error/failures.dart';
import '../../features/chat/domain/chat_message.dart';

class FirebaseAiService {
  static const _responseTerminator = '[END_OF_RESPONSE]';
  static const _completionInstructions =
      'Always provide a complete, fully finished answer. '
      'Do not stop mid-sentence or mid-list. '
      'When your answer is fully complete, end with the exact token '
      '$_responseTerminator';
  static const _continuationPrompt =
      'Continue exactly from where you stopped. '
      'Do not restart, summarize, or repeat previous text. '
      'Only send the missing continuation, and end the final completed answer '
      'with [END_OF_RESPONSE].';
  static const _maxContinuationAttempts = 3;

  Future<String> sendMessage({
    required String coachName,
    required String systemInstruction,
    required List<ChatMessage> history,
    required String userMessage,
  }) async {
    if (!_isFirebaseReady()) {
      throw const ServiceFailure(
        'Firebase is not initialized. Verify your Firebase config files and initializeApp setup.',
      );
    }

    try {
      final model = FirebaseAI.vertexAI().generativeModel(
        model: 'gemini-2.5-flash',
        systemInstruction: Content.system(
          '$systemInstruction\n\n$_completionInstructions',
        ),
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 32,
          topP: 0.95,
          maxOutputTokens: 1600,
        ),
      );

      final chat = model.startChat(history: _buildHistory(history));
      return await _sendCompletedResponse(
        chat: chat,
        initialUserMessage: userMessage,
      );
    } catch (error, stackTrace) {
      debugPrint('Firebase AI request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw ServiceFailure('Firebase AI request failed: $error');
    }
  }

  List<Content> _buildHistory(List<ChatMessage> history) {
    return history
        .map((message) {
          final role = message.isFromUser ? 'user' : 'model';
          return Content(role, [TextPart(message.text)]);
        })
        .toList();
  }

  Future<String> _sendCompletedResponse({
    required ChatSession chat,
    required String initialUserMessage,
  }) async {
    var response = await chat.sendMessage(Content.text(initialUserMessage));
    var combinedText = _extractText(response);
    var attempts = 0;

    while (_needsContinuation(response, combinedText)) {
      if (attempts >= _maxContinuationAttempts) {
        throw const ServiceFailure(
          'Firebase AI response was cut off repeatedly. Please try again with a shorter request.',
        );
      }

      attempts += 1;
      response = await chat.sendMessage(Content.text(_continuationPrompt));
      final continuationText = _extractText(response);
      combinedText = _mergeResponseText(combinedText, continuationText);
    }

    return _normalizeCompletedText(combinedText);
  }

  String _extractText(GenerateContentResponse response) {
    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw const ServiceFailure(
        'Firebase AI returned an empty response. Check model access and backend configuration.',
      );
    }
    return text;
  }

  bool _needsContinuation(GenerateContentResponse response, String text) {
    if (_containsResponseTerminator(text)) {
      return false;
    }

    final candidate =
        response.candidates.isNotEmpty ? response.candidates.first : null;
    if (candidate?.finishReason == FinishReason.maxTokens) {
      return true;
    }

    return !_looksComplete(text);
  }

  bool _containsResponseTerminator(String text) {
    return text.contains(_responseTerminator);
  }

  String _normalizeCompletedText(String text) {
    return text.replaceAll(_responseTerminator, '').trim();
  }

  bool _looksComplete(String text) {
    final normalized = _normalizeCompletedText(text).trimRight();
    if (normalized.isEmpty) {
      return false;
    }

    const endings = ['.', '!', '?', '"', '\'', ')', ']', '`'];
    return endings.any(normalized.endsWith);
  }

  String _mergeResponseText(String current, String continuation) {
    final normalizedCurrent = _normalizeCompletedText(current).trimRight();
    final normalizedContinuation = continuation.trimLeft();

    if (normalizedCurrent.isEmpty) {
      return normalizedContinuation;
    }

    if (normalizedContinuation.isEmpty) {
      return normalizedCurrent;
    }

    final needsSpace = !_endsWithWhitespace(normalizedCurrent) &&
        !_startsWithPunctuation(normalizedContinuation);

    return needsSpace
        ? '$normalizedCurrent $normalizedContinuation'
        : '$normalizedCurrent$normalizedContinuation';
  }

  bool _endsWithWhitespace(String value) {
    if (value.isEmpty) {
      return false;
    }

    final lastCharacter = value[value.length - 1];
    return RegExp(r'\s').hasMatch(lastCharacter);
  }

  bool _startsWithPunctuation(String value) {
    const punctuation = {'.', ',', ';', ':', '!', '?', ')', ']', '}'};
    return value.isNotEmpty && punctuation.contains(value[0]);
  }

  bool _isFirebaseReady() {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }
}
