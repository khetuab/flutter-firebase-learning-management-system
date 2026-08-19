import 'package:cloud_firestore/cloud_firestore.dart';

class AssignmentSubmission {
  final String id;
  final String assignmentId;
  final String studentId;
  final String submissionUrl;
  final DateTime submittedAt;
  final String feedback;
  final double score;
  final String gradedBy;


  AssignmentSubmission({
    required this.id,
    required this.assignmentId,
    required this.studentId,
    required this.submissionUrl,
    required this.submittedAt,
    required this.feedback,
    required this.score,
    required this.gradedBy,
  });


  factory AssignmentSubmission.fromMap(String id, Map<String, dynamic> data) => AssignmentSubmission(
    id: id,
    assignmentId: data['assignmentId'],
    studentId: data['studentId'],
    submissionUrl: data['submissionUrl'],
    submittedAt: (data['submittedAt'] as Timestamp).toDate(),
    feedback: data['feedback'],
    score: (data['score'] ?? 0.0).toDouble(),
    gradedBy: data['gradedBy'],
  );


  Map<String, dynamic> toMap() => {
    'assignmentId': assignmentId,
    'studentId': studentId,
    'submissionUrl': submissionUrl,
    'submittedAt': submittedAt,
    'feedback': feedback,
    'score': score,
    'gradedBy': gradedBy,
  };
}