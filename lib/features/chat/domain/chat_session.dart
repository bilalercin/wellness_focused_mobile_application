import 'package:equatable/equatable.dart';

import '../../coaches/domain/coach.dart';

class ChatSession extends Equatable {
  const ChatSession({
    required this.id,
    required this.coach,
    required this.updatedAt,
    required this.lastMessageSnippet,
  });

  final String id;
  final Coach coach;
  final DateTime updatedAt;
  final String lastMessageSnippet;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'coach': coach.toJson(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastMessageSnippet': lastMessageSnippet,
    };
  }

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as String,
      coach: Coach.fromJson(Map<String, dynamic>.from(json['coach'] as Map)),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastMessageSnippet: json['lastMessageSnippet'] as String,
    );
  }

  ChatSession copyWith({DateTime? updatedAt, String? lastMessageSnippet}) {
    return ChatSession(
      id: id,
      coach: coach,
      updatedAt: updatedAt ?? this.updatedAt,
      lastMessageSnippet: lastMessageSnippet ?? this.lastMessageSnippet,
    );
  }

  @override
  List<Object?> get props => [id, coach, updatedAt, lastMessageSnippet];
}
