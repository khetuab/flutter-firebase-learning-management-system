// lib/student/forum/models/forum_reply.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ForumReply {
  final String id;
  final String threadId;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final int voteCount;
  final bool isInstructorReply;
  final bool isSolution;
  final String? parentReplyId;

  ForumReply({
    required this.id,
    required this.threadId,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.voteCount = 0,
    this.isInstructorReply = false,
    this.isSolution = false,
    this.parentReplyId,
  });

  factory ForumReply.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ForumReply(
      id: doc.id,
      threadId: data['threadId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous',
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      voteCount: data['voteCount'] ?? 0,
      isInstructorReply: data['isInstructorReply'] ?? false,
      isSolution: data['isSolution'] ?? false,
      parentReplyId: data['parentReplyId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'threadId': threadId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'voteCount': voteCount,
      'isInstructorReply': isInstructorReply,
      'isSolution': isSolution,
      'parentReplyId': parentReplyId,
    };
  }

  String get formattedDate {
    return DateFormat('MMM d, y • h:mm a').format(createdAt);
  }

  ForumReply copyWith({
    String? id,
    String? threadId,
    String? authorId,
    String? authorName,
    String? content,
    DateTime? createdAt,
    int? voteCount,
    bool? isInstructorReply,
    bool? isSolution,
    String? parentReplyId,
  }) {
    return ForumReply(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      voteCount: voteCount ?? this.voteCount,
      isInstructorReply: isInstructorReply ?? this.isInstructorReply,
      isSolution: isSolution ?? this.isSolution,
      parentReplyId: parentReplyId ?? this.parentReplyId,
    );
  }
}