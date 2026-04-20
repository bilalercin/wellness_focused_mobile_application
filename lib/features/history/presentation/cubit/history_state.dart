import 'package:equatable/equatable.dart';

import '../../../chat/domain/chat_session.dart';

enum HistoryStatus { initial, loading, loaded, empty, failure }

class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.sessions = const [],
    this.errorMessage,
  });

  final HistoryStatus status;
  final List<ChatSession> sessions;
  final String? errorMessage;

  HistoryState copyWith({
    HistoryStatus? status,
    List<ChatSession>? sessions,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return HistoryState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, sessions, errorMessage];
}
