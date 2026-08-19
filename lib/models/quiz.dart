import 'package:learning_management_system/models/quiz_question.dart';
import 'package:flutter/foundation.dart';

class Quiz {
  final String id;
  final String courseId;
  final String moduleId;
  final String title;
  final int timeLimit; // in minutes
  final int passingScore; // percentage
  final int totalQuestions;
  final List<QuizQuestion> questions;
  final int submissionsCount;
  final double weight;

  Quiz({
    required this.id,
    required this.courseId,
    required this.moduleId,
    required this.title,
    required this.timeLimit,
    required this.passingScore,
    required this.questions,
    this.submissionsCount = 0,
    this.weight = 1.0,
    required int totalQuestions,
  }) : totalQuestions = questions.length;

  factory Quiz.fromMap(String id, Map<String, dynamic> data) {
    try {
      final questions = _parseQuestions(data['questions']);
      return Quiz(
        id: id,
        courseId: _parseString(data['courseId'], 'courseId'),
        moduleId: _parseString(data['moduleId'], 'moduleId'),
        title: _parseString(data['title'], 'title', fallback: 'Untitled Quiz'),
        timeLimit: _parseInt(data['timeLimit'], 'timeLimit', fallback: 30),
        passingScore: _parseInt(data['passingScore'], 'passingScore', fallback: 70),
        weight: _parseDouble(data['weight'], 'weight', fallback: 1.0),
        questions: questions,
        submissionsCount: _parseInt(data['submissionsCount'], 'submissionsCount'),
        totalQuestions:  _parseInt(data['totalQuestions'], 'totalQuestions'),
      );
    } catch (e, stackTrace) {
      debugPrint('Error parsing Quiz $id: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Data: ${data.toString()}');
      rethrow;
    }
  }

  static String _parseString(dynamic value, String fieldName, {String fallback = ''}) {
    if (value == null) {
      debugPrint('Warning: $fieldName is null, using fallback: $fallback');
      return fallback;
    }
    return value.toString();
  }

  static int _parseInt(dynamic value, String fieldName, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  static double _parseDouble(dynamic value, String fieldName, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  static List<QuizQuestion> _parseQuestions(dynamic questionsData) {
    if (questionsData == null) {
      debugPrint('Warning: questions data is null, using empty list');
      return [];
    }

    try {
      if (questionsData is! List) {
        debugPrint('Warning: questions data is not a list');
        return [];
      }

      return questionsData.map((q) {
        try {
          return QuizQuestion.fromMap(
            q['id']?.toString() ?? '',
            q is Map ? Map<String, dynamic>.from(q) : <String, dynamic>{},
          );
        } catch (e, stackTrace) {
          debugPrint('Error parsing question: $e');
          debugPrint('Stack trace: $stackTrace');
          debugPrint('Question data: $q');
          return QuizQuestion(
            id: '',
            question: 'Invalid Question',
            type: 'MCQ',
            options: const [],
            correctOptionIndex: 0,
            quizId: '',
          );
        }
      }).toList();
    } catch (e, stackTrace) {
      debugPrint('Error parsing questions list: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  Map<String, dynamic> toMap() {
    // Convert questions to Firestore-compatible format
    final questionsList = questions.map((q) {
      final map = q.toMap();
      // Ensure all map keys are strings
      return map.map((key, value) => MapEntry(key.toString(), value));
    }).toList();

    return {
      'courseId': courseId,
      'moduleId': moduleId,
      'title': title,
      'timeLimit': timeLimit,
      'passingScore': passingScore,
      'totalQuestions': totalQuestions,
      'questions': questionsList,
      'submissionsCount': submissionsCount,
      'weight': weight,
    };
  }

  Quiz copyWith({
    String? id,
    String? courseId,
    String? moduleId,
    String? title,
    int? timeLimit,
    int? totalQuestions,
    int? passingScore,
    List<QuizQuestion>? questions,
    int? submissionsCount,
    double? weight,

  }) {
    return Quiz(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      timeLimit: timeLimit ?? this.timeLimit,
      passingScore: passingScore ?? this.passingScore,
      questions: questions ?? List.from(this.questions),
      submissionsCount: submissionsCount ?? this.submissionsCount,
      weight: weight ?? this.weight,
      totalQuestions: totalQuestions ?? this.totalQuestions,
    );
  }

  @override
  String toString() {
    return 'Quiz{id: $id, title: $title, questions: ${questions.length}, submissions: $submissionsCount}';
  }
}