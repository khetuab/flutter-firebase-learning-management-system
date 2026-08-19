// lib/student/forum/screens/thread_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/forum_controller.dart';
import '../models/forum_thread.dart';
import '../models/forum_reply.dart';
import '../widgets/reply_card.dart';
import '../widgets/new_reply_dialog.dart';

class ThreadDetailScreen extends StatefulWidget {
  final String threadId;
  const ThreadDetailScreen({super.key, required this.threadId});

  @override
  State<ThreadDetailScreen> createState() => _ThreadDetailScreenState();
}

class _ThreadDetailScreenState extends State<ThreadDetailScreen> {
  final ForumController _controller = Get.find();
  ForumThread? _thread;
  List<ForumReply> _replies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadThread();
  }


  Future<void> _loadThread() async {
    try {
      _thread = await _controller.getThread(widget.threadId); // Use widget.threadId
      _replies = await _controller.getRepliesForThread(widget.threadId); // Use widget.threadId
    } catch (e) {
      Get.snackbar('Error', 'Failed to load thread');
    } finally {
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final isInstructor = _controller.userRole == 'INSTRUCTOR';
    final isThreadAuthor = _thread?.authorId == _controller.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(_thread?.title ?? 'Thread'),
        actions: [
          if (isInstructor || isThreadAuthor) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editThread(context),
              tooltip: 'Edit Thread',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteThread(),
              tooltip: 'Delete Thread',
            ),
          ],
          if (isInstructor)
            IconButton(
              icon: Icon(_thread?.isPinned ?? false
                  ? Icons.push_pin
                  : Icons.push_pin_outlined),
              onPressed: () => _togglePinThread(),
              tooltip: _thread?.isPinned ?? false
                  ? 'Unpin Thread'
                  : 'Pin Thread',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _thread == null
          ? const Center(child: Text('Thread not found'))
          : Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                child: Text(_thread!.authorName[0]),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _thread!.authorName,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    _thread!.formattedDate,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              if (_thread!.isPinned)
                                const Tooltip(
                                  message: 'Pinned',
                                  child: Icon(Icons.push_pin, size: 16),
                                ),
                              if (_thread!.isClosed)
                                const Tooltip(
                                  message: 'Closed',
                                  child: Icon(Icons.lock, size: 16),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _thread!.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(_thread!.content),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.thumb_up),
                                onPressed: () => _voteThread(1),
                                tooltip: 'Upvote',
                              ),
                              Text(_thread!.voteCount.toString()),
                              IconButton(
                                icon: const Icon(Icons.thumb_down),
                                onPressed: () => _voteThread(-1),
                                tooltip: 'Downvote',
                              ),
                              const Spacer(),
                              Text('${_thread!.replyCount} replies'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Replies',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (_thread!.isQuestion && isInstructor)
                          Text(
                            'Mark replies as solution',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.blue),
                          ),
                      ],
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _replies.length,
                    itemBuilder: (context, index) {
                      final reply = _replies[index];
                      return ReplyCard(
                        reply: reply,
                        onVote: (value) => _voteReply(reply.id, value),
                        onMarkSolution: _thread!.isQuestion &&
                            (isThreadAuthor || isInstructor)
                            ? () => _markAsSolution(reply.id)
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () => _showNewReplyDialog(context),
              child: const Text('Add Reply'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _voteThread(int value) async {
    try {
      await _controller.voteThread(widget.threadId, value); // Changed here
      await _loadThread();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> _voteReply(String replyId, int value) async {
    try {
      await _controller.voteReply(replyId, value);
      await _loadThread(); // Refresh data
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> _editThread(BuildContext context) async {
    // Implement thread editing
  }

  Future<void> _deleteThread() async {
    final confirm = await Get.dialog(
      AlertDialog(
        title: const Text('Delete Thread'),
        content: const Text('Are you sure you want to delete this thread?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _controller.deleteThread(widget.threadId);
        Get.back();
        Get.snackbar('Success', 'Thread deleted');
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete thread: ${e.toString()}');
      }
    }
  }

  Future<void> _togglePinThread() async {
    try {
      await _controller.togglePinThread(
          widget.threadId,
          !(_thread?.isPinned ?? false)
      );
      await _loadThread(); // Refresh the thread data
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle pin: ${e.toString()}');
    }
  }

  Future<void> _markAsSolution(String replyId) async {
    try {
      await _controller.markAsSolution(widget.threadId, replyId); // Changed here
      await _loadThread();
      Get.snackbar('Success', 'Marked as solution');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  void _showNewReplyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => NewReplyDialog(
        onSubmit: (content) async {
          try {
            await _controller.createReply(
              threadId: widget.threadId, // Changed here
              content: content,
            );
            await _loadThread();
            Get.back();
          } catch (e) {
            Get.snackbar('Error', e.toString());
          }
        },
      ),
    );
  }
}