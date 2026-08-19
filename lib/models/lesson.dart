// lib/models/lesson.dart
class Lesson {
  final String id;
  final String moduleId;
  final String title;
  final String videoUrl;
  final String description;
  final List<String> downloadables;
  final int order;
  final double weight;

  Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.videoUrl,
    required this.description,
    required this.downloadables,
    required this.order,
    this.weight = 1.0,
  });

  factory Lesson.fromMap(String id, Map<String, dynamic> data) => Lesson(
    id: id,
    moduleId: data['moduleId'],
    title: data['title'],
    videoUrl: data['videoUrl'] ?? '',
    description: data['description'] ?? '',
    weight: data['weight'] ?? '',
    downloadables: List<String>.from(data['downloadables'] ?? []),
    order: data['order'] ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'moduleId': moduleId,
    'title': title,
    'videoUrl': videoUrl,
    'description': description,
    'weight': weight,
    'downloadables': downloadables,
    'order': order,
  };

  Lesson copyWith({
    String? id,
    String? moduleId,
    String? title,
    String? videoUrl,
    String? description,
    List<String>? downloadables,
    int? order,
  }) {
    return Lesson(
      id: id ?? this.id,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      videoUrl: videoUrl ?? this.videoUrl,
      description: description ?? this.description,
      downloadables: downloadables ?? List.from(this.downloadables),
      order: order ?? this.order,
    );
  }
}