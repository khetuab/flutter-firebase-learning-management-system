import 'package:cloud_firestore/cloud_firestore.dart';

enum ReportType { CSV, PDF, Excel }

class Report {
  final String id;
  final String title;
  final String courseId;
  final String courseName;
  final Timestamp createdAt;
  final String downloadUrl;
  final ReportType type;
  final int studentCount;

  Report({
    required this.id,
    required this.title,
    required this.courseId,
    required this.courseName,
    required this.createdAt,
    required this.downloadUrl,
    required this.type,
    required this.studentCount,
  });

  factory Report.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Report(
      id: doc.id,
      title: data['title'] ?? 'Untitled Report',
      courseId: data['courseId'],
      courseName: data['courseName'] ?? 'Unknown Course',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      downloadUrl: data['downloadUrl'],
      type: _parseReportType(data['type']),
      studentCount: data['studentCount'] ?? 0,
    );
  }

  static ReportType _parseReportType(String type) {
    switch (type.toLowerCase()) {
      case 'pdf': return ReportType.PDF;
      case 'excel': return ReportType.Excel;
      default: return ReportType.CSV;
    }
  }
}