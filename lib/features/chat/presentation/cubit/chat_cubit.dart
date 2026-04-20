import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/firebase_ai_service.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/services/remote_config_service.dart';
import '../../../coaches/domain/coach.dart';
import '../../domain/chat_message.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required LocalStorageService localStorageService,
    required RemoteConfigService remoteConfigService,
    required FirebaseAiService firebaseAiService,
  }) : _localStorageService = localStorageService,
       _remoteConfigService = remoteConfigService,
       _firebaseAiService = firebaseAiService,
       super(const ChatState());

  final LocalStorageService _localStorageService;
  final RemoteConfigService _remoteConfigService;
  final FirebaseAiService _firebaseAiService;

  @override
  Future<void> close() async {
    final session = state.session;
    if (session != null && !_hasUserMessages(state.messages)) {
      await _localStorageService.deleteSession(session.id);
    }

    return super.close();
  }

  Future<void> initialize({
    required Coach coach,
    String? existingSessionId,
  }) async {
    emit(state.copyWith(status: ChatStatus.loading));

    try {
      final prompts = await _remoteConfigService.fetchCoachSystemInstructions();
      final systemInstruction =
          prompts[coach.systemInstructionKey] ??
          'Fallback persona was used because the prompt was missing.';

      final session = existingSessionId == null
          ? await _localStorageService.createSession(coach: coach)
          : await _localStorageService.getSession(existingSessionId) ??
                await _localStorageService.createSession(coach: coach);

      final messages = await _localStorageService.getMessages(session.id);

      emit(
        state.copyWith(
          status: ChatStatus.ready,
          session: session,
          messages: messages,
          personaPreview: systemInstruction,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      final message = error is AppFailure
          ? error.message
          : 'The chat session could not be prepared.';
      emit(state.copyWith(status: ChatStatus.failure, errorMessage: message));
    }
  }

  Future<void> sendMessage(String rawText) async {
    final trimmed = rawText.trim();
    final session = state.session;
    if (trimmed.isEmpty || session == null || state.isBusy) {
      return;
    }

    final userMessage = ChatMessage.user(sessionId: session.id, text: trimmed);
    final updatedMessages = [...state.messages, userMessage];

    emit(
      state.copyWith(
        status: ChatStatus.sending,
        messages: updatedMessages,
        clearErrorMessage: true,
      ),
    );

    await _localStorageService.appendMessage(userMessage);

    try {
      final reply = await _firebaseAiService.sendMessage(
        coachName: session.coach.name,
        systemInstruction: state.personaPreview ?? '',
        history: state.messages,
        userMessage: trimmed,
      );

      final assistantMessage = ChatMessage.assistant(
        sessionId: session.id,
        text: reply,
      );

      await _localStorageService.appendMessage(assistantMessage);
      final refreshedSession = await _localStorageService.getSession(
        session.id,
      );

      emit(
        state.copyWith(
          status: ChatStatus.ready,
          session: refreshedSession ?? session,
          messages: [...updatedMessages, assistantMessage],
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
      final message = error is AppFailure
          ? error.message
          : 'The assistant could not reply right now.';
      emit(state.copyWith(status: ChatStatus.failure, errorMessage: message));
    }
  }

  Future<bool> deleteCurrentSession() async {
    final session = state.session;
    if (session == null) {
      return false;
    }

    try {
      await _localStorageService.deleteSession(session.id);
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: 'The conversation could not be deleted.',
        ),
      );
      return false;
    }
  }

  bool _hasUserMessages(List<ChatMessage> messages) {
    return messages.any((message) => message.isFromUser);
  }
}
