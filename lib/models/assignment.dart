import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class Assignment {
  final String id;
  final String courseId;
  final String moduleId;
  final String title;
  final String instructions;
  final DateTime dueDate;
  final int maxScore;
  final List<String> referenceFiles;
  final int submissionsCount;
  final double weight;
  final bool dueSoon;

  Assignment({
    required this.id,
    required this.courseId,
    required this.moduleId,
    required this.title,
    required this.instructions,
    required this.dueDate,
    required this.maxScore,
    required this.referenceFiles,
    this.weight = 1.0,
    this.submissionsCount = 0, // Default value
    this.dueSoon = true
  });

  factory Assignment.fromMap(String id, Map<String, dynamic> data) {
    try {
      return Assignment(
        id: id,
        courseId: _parseString(data['courseId'], 'courseId'),
        moduleId: _parseString(data['moduleId'], 'moduleId'),
        title: _parseString(data['title'], 'title', fallback: 'Untitled Assignment'),
        instructions: _parseString(data['instructions'], 'instructions'),
        dueDate: _parseDate(data['dueDate']),
        maxScore: _parseInt(data['maxScore'], 'maxScore', fallback: 100),
        referenceFiles: _parseReferenceFiles(data['referenceFiles']),
        weight: _parseDouble(data['weight'], 'weight', fallback: 1.0),
        submissionsCount: _parseInt(data['submissionsCount'], 'submissionsCount'),
      );
    } catch (e, stackTrace) {
      debugPrint('Error parsing Assignment $id: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Data: $data');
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
    if (value == null) {
      debugPrint('Warning: $fieldName is null, using fallback: $fallback');
      return fallback;
    }
    return (value is num) ? value.toInt() : int.tryParse(value.toString()) ?? fallback;
  }

  static double _parseDouble(dynamic value, String fieldName, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now().add(const Duration(days: 7));
    if (date is Timestamp) return date.toDate();
    if (date is DateTime) return date;
    throw FormatException('Invalid date format: $date');
  }

  static List<String> _parseReferenceFiles(dynamic files) {
    if (files == null) return [];
    try {
      return List<String>.from(files);
    } catch (e) {
      debugPrint('Error parsing reference files: $e');
      return [];
    }
  }

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'moduleId': moduleId,
    'title': title,
    'instructions': instructions,
    'dueDate': Timestamp.fromDate(dueDate),
    'maxScore': maxScore,
    'weight': weight,
    'referenceFiles': referenceFiles,
    'submissionsCount': submissionsCount,
  };

  Assignment copyWith({
    String? id,
    String? courseId,
    String? moduleId,
    String? title,
    String? instructions,
    DateTime? dueDate,
    int? maxScore,
    List<String>? referenceFiles,
    int? submissionsCount,
    double? weight
  }) {
    return Assignment(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      instructions: instructions ?? this.instructions,
      dueDate: dueDate ?? this.dueDate,
      maxScore: maxScore ?? this.maxScore,
      referenceFiles: referenceFiles ?? List.from(this.referenceFiles),
      submissionsCount: submissionsCount ?? this.submissionsCount,
      weight: weight ?? this.weight,
    );
  }
}