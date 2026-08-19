// lib/student/forum/widgets/thread_card.dart
import 'package:flutter/material.dart';
import '../models/forum_thread.dart';

class ThreadCard extends StatelessWidget {
  final ForumThread thread;
  final VoidCallback onTap;

  const ThreadCard({
    super.key,
    required this.thread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    child: Text(thread.authorName[0]),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        thread.authorName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        thread.formattedDate,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (thread.isPinned)
                    const Icon(Icons.push_pin, size: 16),
                  if (thread.isQuestion)
                    const Icon(Icons.question_mark, size: 16),
                  if (thread.isClosed)
                    const Icon(Icons.lock, size: 16),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                thread.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                thread.content.length > 100
                    ? '${thread.content.substring(0, 100)}...'
                    : thread.content,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.thumb_up, size: 16),
                  Text(' ${thread.voteCount}'),
                  const SizedBox(width: 16),
                  const Icon(Icons.comment, size: 16),
                  Text(' ${thread.replyCount}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}