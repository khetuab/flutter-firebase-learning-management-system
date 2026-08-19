import 'package:cloud_firestore/cloud_firestore.dart';

class QuizAttempt {
  final String id;
  final String quizId;
  final String studentId;
  final int score;
  final Map<String, dynamic> answers; // questionId -> selected answer
  final DateTime submittedAt;
  final bool passed;

  QuizAttempt({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.score,
    required this.answers,
    required this.submittedAt,
    required this.passed,
  });

  factory QuizAttempt.fromMap(String id, Map<String, dynamic> data) => QuizAttempt(
    id: id,
    quizId: data['quizId'],
    studentId: data['studentId'],
    score: data['score'],
    answers: Map<String, dynamic>.from(data['answers']),
    submittedAt: (data['submittedAt'] as Timestamp).toDate(),
    passed: data['passed'],
  );

  Map<String, dynamic> toMap() => {
    'quizId': quizId,
    'studentId': studentId,
    'score': score,
    'answers': answers,
    'submittedAt': submittedAt,
    'passed': passed,
  };
}