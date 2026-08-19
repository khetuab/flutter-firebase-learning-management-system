import 'package:cloud_firestore/cloud_firestore.dart';

class StudentProfile {
  final String userId;
  final DateTime enrolledDate;
  final int totalCompletedCourses;
  final int certificatesEarned;

  StudentProfile({
    required this.userId,
    required this.enrolledDate,
    required this.totalCompletedCourses,
    required this.certificatesEarned,
  });

  factory StudentProfile.fromMap(Map<String, dynamic> data) => StudentProfile(
    userId: data['userId'],
    enrolledDate: (data['enrolledDate'] as Timestamp).toDate(),
    totalCompletedCourses: data['totalCompletedCourses'],
    certificatesEarned: data['certificatesEarned'],
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'enrolledDate': enrolledDate,
    'totalCompletedCourses': totalCompletedCourses,
    'certificatesEarned': certificatesEarned,
  };
}