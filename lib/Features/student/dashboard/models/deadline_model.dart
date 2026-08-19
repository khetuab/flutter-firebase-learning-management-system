import 'package:cloud_firestore/cloud_firestore.dart';

class Deadline {
  final String id;
  final String courseId;
  final String courseTitle;
  final String title;
  final String type; // 'assignment' or 'quiz'
  final DateTime dueDate;
  final bool isCompleted;

  Deadline({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.title,
    required this.type,
    required this.dueDate,
    required this.isCompleted,
  });

  factory Deadline.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Deadline(
      id: doc.id,
      courseId: data['courseId'],
      courseTitle: data['courseTitle'] ?? 'Untitled Course',
      title: data['title'] ?? 'Untitled Task',
      type: data['type'] ?? 'assignment',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      isCompleted: data['isCompleted'] ?? false,
    );
  }
}