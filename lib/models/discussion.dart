import 'package:cloud_firestore/cloud_firestore.dart';

class Discussion {
  final String id;
  final String courseId;
  final String postedBy;
  final String title;
  final String body;
  final String? parentId; // null if top-level post
  final DateTime createdAt;

  Discussion({
    required this.id,
    required this.courseId,
    required this.postedBy,
    required this.title,
    required this.body,
    this.parentId,
    required this.createdAt,
  });

  factory Discussion.fromMap(String id, Map<String, dynamic> data) => Discussion(
    id: id,
    courseId: data['courseId'],
    postedBy: data['postedBy'],
    title: data['title'],
    body: data['body'],
    parentId: data['parentId'],
    createdAt: (data['createdAt'] as Timestamp).toDate(),
  );

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'postedBy': postedBy,
    'title': title,
    'body': body,
    'parentId': parentId,
    'createdAt': createdAt,
  };
}