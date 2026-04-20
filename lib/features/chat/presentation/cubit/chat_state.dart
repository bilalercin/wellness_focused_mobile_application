import 'package:equatable/equatable.dart';

import '../../domain/chat_message.dart';
import '../../domain/chat_session.dart';

enum ChatStatus { initial, loading, ready, sending, failure }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.session,
    this.messages = const [],
    this.personaPreview,
    this.errorMessage,
  });

  final ChatStatus status;
  final ChatSession? session;
  final List<ChatMessage> messages;
  final String? personaPreview;
  final String? errorMessage;

  bool get isBusy =>
      status == ChatStatus.loading || status == ChatStatus.sending;

  ChatState copyWith({
    ChatStatus? status,
    ChatSession? session,
    List<ChatMessage>? messages,
    String? personaPreview,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ChatState(
      status: status ?? this.status,
      session: session ?? this.session,
      messages: messages ?? this.messages,
      personaPreview: personaPreview ?? this.personaPreview,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    messages,
    personaPreview,
    errorMessage,
  ];
}
