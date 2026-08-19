import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class QuizSubmission {
  final String id;
  final String quizId;
  final String studentId;
  final Map<int, dynamic> answers; // Using int keys for your application logic
  final double score;
  final int correctAnswers;
  final int totalQuestions;
  final DateTime submittedAt;
  final bool isGraded;
  final String courseId;
  final String moduleId;

  QuizSubmission({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.answers,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.submittedAt,
    required this.isGraded,
    required this.courseId,
    required this.moduleId,
  });

  factory QuizSubmission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Convert string keys back to integers
    final answers = (data['answers'] as Map<String, dynamic>).map<int, dynamic>(
          (key, value) => MapEntry(int.parse(key), value),
    );

    return QuizSubmission(
      id: doc.id,
      quizId: data['quizId'] as String,
      studentId: data['studentId'] as String,
      answers: answers,
      score: (data['score'] as num).toDouble(),
      correctAnswers: data['correctAnswers'] as int,
      totalQuestions: data['totalQuestions'] as int,
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      isGraded: data['isGraded'] as bool,
      courseId: data['courseId'] as String,
      moduleId: data['moduleId'] as String,
    );
  }

  Map<String, dynamic> toFirestore() {
    // Convert int keys to strings for Firestore
    final answersWithStringKeys = answers.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
    );

    return {
      'quizId': quizId,
      'studentId': studentId,
      'answers': answersWithStringKeys,
      'score': score,
      'correctAnswers': correctAnswers,
      'totalQuestions': totalQuestions,
      'submittedAt': submittedAt,
      'isGraded': isGraded,
      'courseId': courseId,
      'moduleId': moduleId,
    };
  }
}