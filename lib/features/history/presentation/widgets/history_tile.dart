import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../chat/domain/chat_session.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.session, required this.onTap});

  final ChatSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final relative = _formatDate(session.updatedAt);

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: session.coach.accentColor.withValues(alpha: 0.16),
          child: Icon(session.coach.iconData, color: session.coach.accentColor),
        ),
        title: Text(
          session.coach.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            session.lastMessageSnippet,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Text(relative, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final now = DateTime.now();
    final difference = now.difference(value);

    if (difference.inDays == 0) {
      return DateFormat.Hm().format(value);
    }
    if (difference.inDays == 1) {
      return 'Yesterday';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }
    return DateFormat.MMMd().format(value);
  }
}
