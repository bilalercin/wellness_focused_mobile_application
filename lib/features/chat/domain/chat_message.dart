import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

enum ChatMessageRole { user, assistant }

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.sessionId,
    required this.text,
    required this.role,
    required this.createdAt,
  });

  factory ChatMessage.user({
    required String sessionId,
    required String text,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: const Uuid().v4(),
      sessionId: sessionId,
      text: text,
      role: ChatMessageRole.user,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  factory ChatMessage.assistant({
    required String sessionId,
    required String text,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: const Uuid().v4(),
      sessionId: sessionId,
      text: text,
      role: ChatMessageRole.assistant,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  final String id;
  final String sessionId;
  final String text;
  final ChatMessageRole role;
  final DateTime createdAt;

  bool get isFromUser => role == ChatMessageRole.user;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'sessionId': sessionId,
      'text': text,
      'role': role.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      sessionId: json['sessionId'] as String,
      text: json['text'] as String,
      role: ChatMessageRole.values.firstWhere(
        (value) => value.name == json['role'],
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, sessionId, text, role, createdAt];
}
