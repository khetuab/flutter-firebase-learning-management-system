import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class Submission {
  final String id;
  final String assignmentId;
  final String quizId;
  final String studentId;
  final String? answerText;
  final List<String>? attachedFiles;
  final double? score;
  final String? feedback;
  final DateTime submittedAt;
  final bool isGraded;

  Submission({
    required this.id,
    required this.assignmentId,
    required this.quizId,
    required this.studentId,
    this.answerText,
    this.attachedFiles,
    this.score,
    this.feedback,
    required this.submittedAt,
    required this.isGraded,
  });

  factory Submission.fromMap(String id, Map<String, dynamic> data) {
    try {
      return Submission(
        id: id,
        assignmentId: _parseString(data['assignmentId'], 'assignmentId', fallback: ''),
        quizId: _parseString(data['quizId'], 'quizId', fallback: ''),
        studentId: _parseString(data['studentId'], 'studentId'),
        answerText: data['answerText'],
        attachedFiles: _parseFiles(data['attachedFiles']),
        score: data['score']?.toDouble(),
        feedback: data['feedback'],
        submittedAt: _parseDate(data['submittedAt']),
        isGraded: data['isGraded'] ?? false,
      );
    } catch (e, stackTrace) {
      debugPrint('Error parsing Submission $id: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  static String _parseString(dynamic value, String fieldName, {String fallback = ''}) {
    return value?.toString() ?? fallback;
  }

  static DateTime _parseDate(dynamic date) {
    if (date is Timestamp) return date.toDate();
    if (date is DateTime) return date;
    return DateTime.now();
  }

  static List<String> _parseFiles(dynamic files) {
    if (files == null) return [];
    return List<String>.from(files);
  }

  Map<String, dynamic> toMap() => {
    'assignmentId': assignmentId,
    'quizId': quizId,
    'studentId': studentId,
    'answerText': answerText,
    'attachedFiles': attachedFiles,
    'score': score,
    'feedback': feedback,
    'submittedAt': Timestamp.fromDate(submittedAt),
    'isGraded': isGraded,
  };
}
