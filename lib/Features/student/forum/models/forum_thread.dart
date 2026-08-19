// lib/student/forum/models/forum_thread.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ForumThread {
  final String id;
  final String courseId;
  final String authorId;
  final String authorName;
  final String title;
  final String content;
  final DateTime createdAt;
  final List<String> attachmentUrls;
  final int voteCount;
  final int replyCount;
  final bool isQuestion;
  final bool isPinned;
  final bool isClosed;

  ForumThread({
    required this.id,
    required this.courseId,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.content,
    required this.createdAt,
    this.attachmentUrls = const [],
    this.voteCount = 0,
    this.replyCount = 0,
    this.isQuestion = true,
    this.isPinned = false,
    this.isClosed = false,
  });

  factory ForumThread.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ForumThread(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous',
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attachmentUrls: List<String>.from(data['attachmentUrls'] ?? []),
      voteCount: data['voteCount'] ?? 0,
      replyCount: data['replyCount'] ?? 0,
      isQuestion: data['isQuestion'] ?? true,
      isPinned: data['isPinned'] ?? false,
      isClosed: data['isClosed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'authorId': authorId,
      'authorName': authorName,
      'title': title,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'attachmentUrls': attachmentUrls,
      'voteCount': voteCount,
      'replyCount': replyCount,
      'isQuestion': isQuestion,
      'isPinned': isPinned,
      'isClosed': isClosed,
    };
  }

  String get formattedDate {
    return DateFormat('MMM d, y • h:mm a').format(createdAt);
  }

  ForumThread copyWith({
    String? id,
    String? courseId,
    String? authorId,
    String? authorName,
    String? title,
    String? content,
    DateTime? createdAt,
    List<String>? attachmentUrls,
    int? voteCount,
    int? replyCount,
    bool? isQuestion,
    bool? isPinned,
    bool? isClosed,
  }) {
    return ForumThread(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      voteCount: voteCount ?? this.voteCount,
      replyCount: replyCount ?? this.replyCount,
      isQuestion: isQuestion ?? this.isQuestion,
      isPinned: isPinned ?? this.isPinned,
      isClosed: isClosed ?? this.isClosed,
    );
  }
}