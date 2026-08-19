import 'package:cloud_firestore/cloud_firestore.dart';
class Enrollment {
  final String id;
  final String userId;
  final String courseId;
  final double progress;
  final String status; // 'ACTIVE', 'COMPLETED', 'DROPPED'
  final DateTime enrolledAt;
  final DateTime? completedAt;

  Enrollment({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.progress,
    required this.status,
    required this.enrolledAt,
    this.completedAt,
  });

  factory Enrollment.fromMap(String id, Map<String, dynamic> data) => Enrollment(
    id: id,
    userId: data['userId'],
    courseId: data['courseId'],
    progress: (data['progress'] ?? 0.0).toDouble(),
    status: data['status'],
    enrolledAt: (data['enrolledAt'] as Timestamp).toDate(),
    completedAt: data['completedAt'] != null ? (data['completedAt'] as Timestamp).toDate() : null,
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'courseId': courseId,
    'progress': progress,
    'status': status,
    'enrolledAt': enrolledAt,
    'completedAt': completedAt,
  };
}