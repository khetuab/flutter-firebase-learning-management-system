// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class AnalyticsData {
//   final List<CourseCompletion> completions;
//   final List<CourseGrade> grades;
//   final EnrollmentStats enrollments;
//
//   AnalyticsData({
//     required this.completions,
//     required this.grades,
//     required this.enrollments,
//   });
//
//   factory AnalyticsData.fromFirestore(QuerySnapshot snapshot) {
//     // Parse data from Firebase query
//   }
// }
//
// class CourseCompletion {
//   final String courseId;
//   final String courseName;
//   final double completionRate;
//   final Timestamp lastUpdated;
// }
//
// class CourseGrade {
//   final String courseId;
//   final String courseName;
//   final double averageGrade;
//   final int totalSubmissions;
// }
//
// class EnrollmentStats {
//   final int total;
//   final Map<String, int> byCourse; // {courseId: count}
//   final Map<String, int> monthlyTrend; // {'2023-01': 45}
// }