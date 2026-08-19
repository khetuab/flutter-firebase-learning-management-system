import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_user.dart';

class StudentEnrollment {
  final String id;
  final AppUser student;
  final String courseId;
  final String courseName;
  final double progress;
  final String status; // 'ACTIVE', 'COMPLETED', 'DROPPED'
  final DateTime enrolledAt;
  final DateTime? completedAt;

  StudentEnrollment({
    required this.id,
    required this.student,
    required this.courseId,
    required this.courseName,
    required this.progress,
    required this.status,
    required this.enrolledAt,
    this.completedAt,
  });

  String get progressPercentage => '${(progress * 100).toStringAsFixed(1)}%';

  factory StudentEnrollment.fromFirestore(
      DocumentSnapshot doc,
      AppUser student,
      String courseName,
      ) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentEnrollment(
      id: doc.id,
      student: student,
      courseId: data['courseId'],
      courseName: courseName,
      progress: (data['progress'] ?? 0.0).toDouble(),
      status: data['status'] ?? 'ACTIVE',
      enrolledAt: (data['enrolledAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': student.id,
    'courseId': courseId,
    'progress': progress,
    'status': status,
    'enrolledAt': enrolledAt,
    'completedAt': completedAt,
  };
}