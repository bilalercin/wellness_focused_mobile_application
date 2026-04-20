import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wellness_focused_mobile_application/core/constants/remote_config_keys.dart';
import 'package:wellness_focused_mobile_application/core/services/local_storage_service.dart';
import 'package:wellness_focused_mobile_application/features/chat/domain/chat_message.dart';
import 'package:wellness_focused_mobile_application/features/coaches/domain/coach.dart';

void main() {
  test('persists, restores, and deletes chat history locally', () async {
    final tempDirectory = await Directory.systemTemp.createTemp(
      'wellness_storage_test_',
    );
    addTearDown(() async {
      await Hive.close();
      if (tempDirectory.existsSync()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    final localStorageService = await LocalStorageService.create(
      path: tempDirectory.path,
    );

    const coach = Coach(
      id: 'fitness',
      name: 'Fitness Coach',
      title: 'Strength and consistency',
      summary: 'Simple routines and progressive movement support.',
      icon: 'fitness',
      colorHex: 0xFFC96C4A,
      systemInstructionKey: RemoteConfigKeys.fitnessPrompt,
      welcomeMessage: 'Tell me your current activity level.',
    );

    expect(await localStorageService.listSessions(), isEmpty);

    final session = await localStorageService.createSession(coach: coach);
    await localStorageService.appendMessage(
      ChatMessage.user(sessionId: session.id, text: 'Build me a starter plan'),
    );

    final restoredSessions = await localStorageService.listSessions();
    final restoredMessages = await localStorageService.getMessages(session.id);

    expect(restoredSessions, hasLength(1));
    expect(restoredSessions.single.coach.name, coach.name);
    expect(restoredSessions.single.lastMessageSnippet, 'Build me a starter plan');
    expect(restoredMessages, hasLength(2));
    expect(restoredMessages.last.text, 'Build me a starter plan');

    await localStorageService.deleteSession(session.id);

    expect(await localStorageService.listSessions(), isEmpty);
    expect(await localStorageService.getMessages(session.id), isEmpty);
  });
}
