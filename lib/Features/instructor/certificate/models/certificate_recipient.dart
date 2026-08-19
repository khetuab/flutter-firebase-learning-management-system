import 'package:cloud_firestore/cloud_firestore.dart';

class CertificateRecipient {
  final String studentId;
  final String studentName;
  final String courseId;
  final String courseName;
  final DateTime completionDate;
  final double? score; // Nullable for non-graded courses

  CertificateRecipient({
    required this.studentId,
    required this.studentName,
    required this.courseId,
    required this.courseName,
    DateTime? completionDate,
    this.score,
  }) : completionDate = completionDate ?? DateTime.now();

  factory CertificateRecipient.fromJson(Map<String, dynamic> json) {
    return CertificateRecipient(
      studentId: json['studentId'],
      studentName: json['studentName'],
      courseId: json['courseId'],
      courseName: json['courseName'],
      completionDate: json['completionDate'] != null
          ? _parseFirestoreDate(json['completionDate'])
          : DateTime.now(),
      score: json['score'],
    );
  }
  static DateTime _parseFirestoreDate(dynamic date) {
    if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return DateTime.parse(date);
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'studentName': studentName,
    'courseId': courseId,
    'courseName': courseName,
    'completionDate': completionDate.toIso8601String(),
    'score': score,
  };
}