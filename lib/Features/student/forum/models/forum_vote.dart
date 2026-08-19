// lib/student/forum/models/forum_vote.dart
class ForumVote {
  final String id;
  final String userId;
  final String targetId; // Thread or Reply ID
  final String targetType; // 'thread' or 'reply'
  final int value; // 1 for upvote, -1 for downvote

  ForumVote({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.targetType,
    required this.value,
  });

  factory ForumVote.fromMap(String id, Map<String, dynamic> data) {
    return ForumVote(
      id: id,
      userId: data['userId'] ?? '',
      targetId: data['targetId'] ?? '',
      targetType: data['targetType'] ?? '',
      value: data['value'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'targetId': targetId,
      'targetType': targetType,
      'value': value,
    };
  }
}