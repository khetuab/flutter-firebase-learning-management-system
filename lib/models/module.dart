// lib/models/module.dart
import 'package:learning_management_system/models/assignment.dart';
import 'package:learning_management_system/models/quiz.dart';

import 'lesson.dart';

class Module {
  final String id;
  final String courseId;
  final String title;
  final int order;
  List<Lesson> lessons;
  List<Quiz> quizzes;
  List<Assignment> assignments;

  Module({
    required this.id,
    required this.courseId,
    required this.title,
    required this.order,
    List<Lesson>? lessons,
    List<Quiz>? quizzes,
    List<Assignment>? assignments,
  })  : lessons = lessons ?? [],
        quizzes = quizzes ?? [],
        assignments = assignments ?? [];

  factory Module.fromMap(String id, Map<String, dynamic> data) => Module(
    id: id,
    courseId: data['courseId'],
    title: data['title'],
    order: data['order'] ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'title': title,
    'order': order,
  };

  Module copyWith({
    String? id,
    String? courseId,
    String? title,
    int? order,
    List<Lesson>? lessons,
    List<Quiz>? quizzes,
    List<Assignment>? assignments,
  }) {
    return Module(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      order: order ?? this.order,
      lessons: lessons ?? List.from(this.lessons),
      quizzes: quizzes ?? List.from(this.quizzes),
      assignments: assignments ?? List.from(this.assignments),
    );
  }
}