import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/firebase_ai_service.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/services/remote_config_service.dart';
import '../../../coaches/domain/coach.dart';
import '../../domain/chat_message.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.coach, this.existingSessionId});

  final Coach coach;
  final String? existingSessionId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit(
        localStorageService: context.read<LocalStorageService>(),
        remoteConfigService: context.read<RemoteConfigService>(),
        firebaseAiService: context.read<FirebaseAiService>(),
      )..initialize(coach: coach, existingSessionId: existingSessionId),
      child: _ChatView(coach: coach),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.coach});

  final Coach coach;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _controller = TextEditingController();
  String? _lastShownError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatCubit, ChatState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        final error = state.errorMessage;
        if (error == null || error == _lastShownError) {
          return;
        }

        _lastShownError = error;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
          );
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.coach.name),
              Text(
                widget.coach.title,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          actions: [
            BlocBuilder<ChatCubit, ChatState>(
              buildWhen: (previous, current) =>
                  previous.session != current.session ||
                  previous.status != current.status,
              builder: (context, state) {
                return IconButton(
                  tooltip: 'Delete chat',
                  onPressed: state.session == null || state.isBusy
                      ? null
                      : () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<ChatCubit, ChatState>(
                  builder: (context, state) {
                    if (state.status == ChatStatus.loading ||
                        state.status == ChatStatus.initial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.status == ChatStatus.failure &&
                        state.messages.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            state.errorMessage ?? 'Chat is unavailable.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                      itemCount: state.messages.length + (state.isBusy ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == state.messages.length) {
                          return _TypingBubble(coach: widget.coach);
                        }

                        final message = state.messages[index];
                        return _MessageBubble(message: message);
                      },
                    );
                  },
                ),
              ),
              BlocBuilder<ChatCubit, ChatState>(
                buildWhen: (previous, current) =>
                    previous.errorMessage != current.errorMessage,
                builder: (context, state) {
                  final error = state.errorMessage;
                  if (error == null) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: _ErrorBanner(message: error),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submit(context),
                        decoration: const InputDecoration(
                          hintText:
                              'Ask for a workout, meal plan, or breathing tip...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => _submit(context),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(58, 58),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final text = _controller.text;
    _controller.clear();
    context.read<ChatCubit>().sendMessage(text);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete conversation?'),
          content: Text(
            'This ${widget.coach.name} chat will be removed from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) {
      return;
    }

    final deleted = await context.read<ChatCubit>().deleteCurrentSession();
    if (!deleted || !context.mounted) {
      return;
    }

    Navigator.of(context).pop();
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final alignment = message.isFromUser
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final bubbleColor = message.isFromUser
        ? Theme.of(context).colorScheme.primary
        : Colors.white;
    final textColor = message.isFromUser
        ? Colors.white
        : const Color(0xFF21433B);

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.text,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  DateFormat.Hm().format(message.createdAt),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.coach});

  final Coach coach;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: coach.accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${coach.name} is thinking...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0B8A5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.error_outline_rounded,
                size: 18,
                color: Color(0xFFB85C38),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF8A4428),
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
