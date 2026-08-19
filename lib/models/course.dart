import 'package:cloud_firestore/cloud_firestore.dart';

class Course {
  final String id;
  final String title;
  final String description;
  final String instructorId;
  final String category;
  final String language;
  final String thumbnailUrl;
  final double price;
  final String status; // 'DRAFT', 'PUBLISHED', 'ARCHIVED'
  final bool hasCertificate;
  final bool isPublic;
  final int enrollmentLimit;
  final int totalEnrolled;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final double progress; // Added progress property (0.0 to 1.0)

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorId,
    required this.category,
    required this.language,
    required this.price,
    required this.status,
    required this.hasCertificate,
    required this.isPublic,
    required this.enrollmentLimit,
    required this.totalEnrolled,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.progress, // Added progress to required parameters
    this.updatedAt,
    this.thumbnailUrl = '',
  });

  factory Course.fromMap(String id, Map<String, dynamic> data) => Course(
    id: id,
    title: data['title'] ?? '',
    description: data['description'] ?? '',
    instructorId: data['instructorId'] ?? '',
    category: data['category'] ?? '',
    language: data['language'] ?? 'English',
    thumbnailUrl: data['thumbnailUrl'] ?? '',
    price: (data['price'] ?? 0).toDouble(),
    status: data['status'] ?? 'DRAFT',
    hasCertificate: data['hasCertificate'] ?? false,
    isPublic: data['isPublic'] ?? true,
    enrollmentLimit: data['enrollmentLimit'] ?? 0,
    totalEnrolled: data['totalEnrolled'] ?? 0,
    startDate: (data['startDate'] as Timestamp).toDate(),
    endDate: (data['endDate'] as Timestamp).toDate(),
    createdAt: (data['createdAt'] as Timestamp).toDate(),
    progress: (data['progress'] ?? 0.0).toDouble(), // Added progress
    updatedAt: data['updatedAt'] != null
        ? (data['updatedAt'] as Timestamp).toDate()
        : null,
  );

  factory Course.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return Course.fromMap(snapshot.id, data);
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'instructorId': instructorId,
    'category': category,
    'language': language,
    'thumbnailUrl': thumbnailUrl,
    'price': price,
    'status': status,
    'hasCertificate': hasCertificate,
    'isPublic': isPublic,
    'enrollmentLimit': enrollmentLimit,
    'totalEnrolled': totalEnrolled,
    'startDate': startDate,
    'endDate': endDate,
    'createdAt': createdAt,
    'progress': progress, // Added progress to map
    'updatedAt': updatedAt ?? FieldValue.serverTimestamp(),
  };

  Course copyWith({
    String? id,
    String? title,
    String? description,
    String? instructorId,
    String? category,
    String? language,
    String? thumbnailUrl,
    double? price,
    String? status,
    bool? hasCertificate,
    bool? isPublic,
    int? enrollmentLimit,
    int? totalEnrolled,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? progress, // Added progress parameter
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      instructorId: instructorId ?? this.instructorId,
      category: category ?? this.category,
      language: language ?? this.language,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      price: price ?? this.price,
      status: status ?? this.status,
      hasCertificate: hasCertificate ?? this.hasCertificate,
      isPublic: isPublic ?? this.isPublic,
      enrollmentLimit: enrollmentLimit ?? this.enrollmentLimit,
      totalEnrolled: totalEnrolled ?? this.totalEnrolled,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      progress: progress ?? this.progress, // Added progress
    );
  }

  // Helper method to get progress percentage
  int get progressPercentage => (progress * 100).round();

  // Helper method to check if course is completed
  bool get isCompleted => progress >= 1.0;

  // Helper method to check if course is in progress
  bool get isInProgress => progress > 0.0 && progress < 1.0;

  // Helper method to check if course is not started
  bool get isNotStarted => progress == 0.0;
}