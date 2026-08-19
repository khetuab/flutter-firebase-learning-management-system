// lib/student/forum/widgets/reply_card.dart
import 'package:flutter/material.dart';
import '../models/forum_reply.dart';

class ReplyCard extends StatelessWidget {
  final ForumReply reply;
  final Function(int) onVote;
  final VoidCallback? onMarkSolution;

  const ReplyCard({
    super.key,
    required this.reply,
    required this.onVote,
    this.onMarkSolution,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: reply.isSolution ? Colors.green[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: Text(reply.authorName[0]),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reply.authorName,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      reply.formattedDate,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const Spacer(),
                if (reply.isInstructorReply)
                  const Tooltip(
                    message: 'Instructor',
                    child: Icon(Icons.verified_user, size: 16, color: Colors.blue),
                  ),
                if (reply.isSolution)
                  const Tooltip(
                    message: 'Accepted Solution',
                    child: Icon(Icons.check_circle, size: 16, color: Colors.green),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(reply.content),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.thumb_up, size: 16),
                  onPressed: () => onVote(1),
                ),
                Text(reply.voteCount.toString()),
                IconButton(
                  icon: const Icon(Icons.thumb_down, size: 16),
                  onPressed: () => onVote(-1),
                ),
                const Spacer(),
                if (onMarkSolution != null && !reply.isSolution)
                  TextButton(
                    onPressed: onMarkSolution,
                    child: const Text('Mark as Solution'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}