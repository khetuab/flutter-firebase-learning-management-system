// lib/features/instructor/announcements/models/announcement_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final bool isPublished;

  Announcement({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.createdAt,
    this.scheduledAt,
    this.isPublished = false,
  });

  factory Announcement.fromMap(String id, Map<String, dynamic> data) {
    return Announcement(
      id: id,
      courseId: data['courseId'],
      title: data['title'],
      content: data['content'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      scheduledAt: data['scheduledAt'] != null
          ? (data['scheduledAt'] as Timestamp).toDate()
          : null,
      isPublished: data['isPublished'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledAt': scheduledAt != null
          ? Timestamp.fromDate(scheduledAt!)
          : null,
      'isPublished': isPublished,
    };
  }
}