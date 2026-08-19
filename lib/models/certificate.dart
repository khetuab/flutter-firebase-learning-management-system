import 'package:cloud_firestore/cloud_firestore.dart';

class Certificate {
  final String id;
  final String studentId;
  final String courseId;
  final String? courseName; // Make nullable since we might fetch it later
  final String templateId;
  final DateTime issueDate;
  final String downloadUrl;

  Certificate({
    required this.id,
    required this.studentId,
    required this.courseId,
    this.courseName, // Now optional in constructor
    required this.templateId,
    required this.issueDate,
    required this.downloadUrl,
  });

  // Factory constructor with null checks and course name fetching
  factory Certificate.fromMap(String id, Map<String, dynamic> data) {
    return Certificate(
      id: id,
      studentId: data['studentId'] as String? ?? '',
      courseId: data['courseId'] as String? ?? '',
      courseName: data['courseName'] as String?, // May be null
      templateId: data['templateId'] as String? ?? '',
      issueDate: (data['issueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      downloadUrl: data['downloadUrl'] as String? ?? '',
    );
  }

  // Method to fetch course name if not available
  Future<String> getCourseName() async {
    if (courseName != null && courseName!.isNotEmpty) {
      return courseName!;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('Courses')
          .doc(courseId)
          .get();

      if (doc.exists) {
        return doc.data()?['title'] as String? ?? 'Unknown Course';
      }
      return 'Unknown Course';
    } catch (e) {
      return 'Unknown Course';
    }
  }

  // Convert to map with all fields
  Map<String, dynamic> toMap() => {
    'studentId': studentId,
    'courseId': courseId,
    'courseName': courseName, // May be null
    'templateId': templateId,
    'issueDate': issueDate,
    'downloadUrl': downloadUrl,
  };

  // Create a copy with updated fields
  Certificate copyWith({
    String? id,
    String? studentId,
    String? courseId,
    String? courseName,
    String? templateId,
    DateTime? issueDate,
    String? downloadUrl,
  }) {
    return Certificate(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      templateId: templateId ?? this.templateId,
      issueDate: issueDate ?? this.issueDate,
      downloadUrl: downloadUrl ?? this.downloadUrl,
    );
  }
}