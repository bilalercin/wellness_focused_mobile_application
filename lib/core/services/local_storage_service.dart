import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../features/chat/domain/chat_message.dart';
import '../../features/chat/domain/chat_session.dart';
import '../../features/coaches/domain/coach.dart';

class LocalStorageService {
  LocalStorageService._({
    required Box<dynamic> sessionsBox,
    required Box<dynamic> messagesBox,
    required Box<dynamic> settingsBox,
  }) : _sessionsBox = sessionsBox,
       _messagesBox = messagesBox,
       _settingsBox = settingsBox;

  static const _sessionsBoxName = 'chat_sessions';
  static const _messagesBoxName = 'chat_messages';
  static const _settingsBoxName = 'app_settings';
  static const _hasSeenOnboardingKey = 'has_seen_onboarding';

  static Future<LocalStorageService> create({String? path}) async {
    if (path == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(path);
    }

    final sessionsBox = await Hive.openBox<dynamic>(_sessionsBoxName);
    final messagesBox = await Hive.openBox<dynamic>(_messagesBoxName);
    final settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);

    return LocalStorageService._(
      sessionsBox: sessionsBox,
      messagesBox: messagesBox,
      settingsBox: settingsBox,
    );
  }

  final _uuid = const Uuid();
  final Box<dynamic> _messagesBox;
  final Box<dynamic> _sessionsBox;
  final Box<dynamic> _settingsBox;

  Future<List<ChatSession>> listSessions() async {
    final sessions = _sessionsBox.values
        .map(
          (rawSession) =>
              ChatSession.fromJson(Map<String, dynamic>.from(rawSession as Map)),
        )
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(sessions);
  }

  Future<ChatSession?> getSession(String sessionId) async {
    final rawSession = _sessionsBox.get(sessionId);
    if (rawSession == null) {
      return null;
    }

    return ChatSession.fromJson(Map<String, dynamic>.from(rawSession as Map));
  }

  Future<List<ChatMessage>> getMessages(String sessionId) async {
    final rawMessages = _messagesBox.get(sessionId, defaultValue: const []);
    final messages = (rawMessages as List)
        .map(
          (rawMessage) =>
              ChatMessage.fromJson(Map<String, dynamic>.from(rawMessage as Map)),
        )
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return List.unmodifiable(messages);
  }

  Future<ChatSession> createSession({required Coach coach}) async {
    final session = ChatSession(
      id: _uuid.v4(),
      coach: coach,
      updatedAt: DateTime.now(),
      lastMessageSnippet: coach.welcomeMessage,
    );

    final initialMessages = [
      ChatMessage.assistant(sessionId: session.id, text: coach.welcomeMessage),
    ];

    await _sessionsBox.put(session.id, session.toJson());
    await _messagesBox.put(
      session.id,
      initialMessages.map((message) => message.toJson()).toList(),
    );

    return session;
  }

  Future<void> appendMessage(ChatMessage message) async {
    final existingMessages = (await getMessages(message.sessionId)).toList();
    existingMessages.add(message);
    await _messagesBox.put(
      message.sessionId,
      existingMessages.map((item) => item.toJson()).toList(),
    );

    final currentSession = await getSession(message.sessionId);
    if (currentSession != null) {
      final updatedSession = currentSession.copyWith(
        updatedAt: message.createdAt,
        lastMessageSnippet: message.text,
      );
      await _sessionsBox.put(message.sessionId, updatedSession.toJson());
    }
  }

  Future<void> deleteSession(String sessionId) async {
    await _messagesBox.delete(sessionId);
    await _sessionsBox.delete(sessionId);
  }

  Future<bool> hasSeenOnboarding() async {
    return _settingsBox.get(_hasSeenOnboardingKey, defaultValue: false) == true;
  }

  Future<void> markOnboardingSeen() async {
    await _settingsBox.put(_hasSeenOnboardingKey, true);
  }
}
