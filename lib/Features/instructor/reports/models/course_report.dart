// lib/features/instructor/reports/models/report_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseReport {
  final String id;
  final String courseId;
  final String courseTitle;
  final int totalEnrollments;
  final int completedEnrollments;
  final double averageScore;
  final DateTime startDate;
  final DateTime endDate;

  CourseReport({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.totalEnrollments,
    required this.completedEnrollments,
    required this.averageScore,
    required this.startDate,
    required this.endDate,
  });

  factory CourseReport.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return CourseReport(
      id: snapshot.id,
      courseId: data['courseId'],
      courseTitle: data['courseTitle'],
      totalEnrollments: data['totalEnrollments'],
      completedEnrollments: data['completedEnrollments'],
      averageScore: data['averageScore'].toDouble(),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'courseTitle': courseTitle,
      'totalEnrollments': totalEnrollments,
      'completedEnrollments': completedEnrollments,
      'averageScore': averageScore,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
    };
  }

  double get completionRate {
    return totalEnrollments > 0
        ? (completedEnrollments / totalEnrollments) * 100
        : 0;
  }
}