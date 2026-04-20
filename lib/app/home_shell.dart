import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/coaches/domain/coach.dart';
import '../features/coaches/presentation/pages/coaches_page.dart';
import '../features/history/presentation/cubit/history_cubit.dart';
import '../features/history/presentation/pages/history_page.dart';
import '../shared/widgets/app_bottom_nav.dart';
import '../features/chat/presentation/pages/chat_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  Future<void> _openChat({required Coach coach, String? sessionId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatPage(coach: coach, existingSessionId: sessionId),
      ),
    );

    if (!mounted) {
      return;
    }

    context.read<HistoryCubit>().loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      CoachesPage(onCoachTap: (coach) => _openChat(coach: coach)),
      HistoryPage(
        onSessionTap: (session) =>
            _openChat(coach: session.coach, sessionId: session.id),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            context.read<HistoryCubit>().loadHistory();
          }
        },
      ),
    );
  }
}
