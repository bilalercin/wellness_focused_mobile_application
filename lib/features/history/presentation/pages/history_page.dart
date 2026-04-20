import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/widgets/empty_state.dart';
import '../../../chat/domain/chat_session.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../widgets/history_tile.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.onSessionTap});

  final ValueChanged<ChatSession> onSessionTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chat history',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Saved sessions appear here so the conversation can continue with its existing context.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              switch (state.status) {
                HistoryStatus.initial ||
                HistoryStatus.loading => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
                HistoryStatus.empty => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    title: 'No conversations yet',
                    message:
                        'Start a chat with any coach and the session will show up here.',
                  ),
                ),
                HistoryStatus.failure => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(state.errorMessage ?? 'Something went wrong.'),
                  ),
                ),
                HistoryStatus.loaded => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  sliver: SliverList.separated(
                    itemCount: state.sessions.length,
                    itemBuilder: (context, index) {
                      final session = state.sessions[index];
                      return Dismissible(
                        key: ValueKey(session.id),
                        direction: DismissDirection.endToStart,
                        background: const SizedBox.shrink(),
                        secondaryBackground: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFB95641),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.white,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        confirmDismiss: (_) async {
                          final shouldDelete = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text('Delete conversation?'),
                                content: Text(
                                  'The ${session.coach.name} history will be removed from this device.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              );
                            },
                          );

                          if (shouldDelete != true || !context.mounted) {
                            return false;
                          }

                          return context.read<HistoryCubit>().deleteSession(
                            session.id,
                          );
                        },
                        onDismissed: (_) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${session.coach.name} conversation deleted.',
                              ),
                            ),
                          );
                        },
                        child: HistoryTile(
                          session: session,
                          onTap: () => onSessionTap(session),
                        ),
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                  ),
                ),
              },
            ],
          );
        },
      ),
    );
  }
}
