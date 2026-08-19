class InstructorProfile {
  final String userId;
  final String bio;
  final String expertise;
  final String? linkedinUrl;
  final double rating;
  final int totalCourses;

  InstructorProfile({
    required this.userId,
    required this.bio,
    required this.expertise,
    this.linkedinUrl,
    required this.rating,
    required this.totalCourses,
  });

  factory InstructorProfile.fromMap(Map<String, dynamic> data) => InstructorProfile(
    userId: data['userId'],
    bio: data['bio'],
    expertise: data['expertise'],
    linkedinUrl: data['linkedinUrl'],
    rating: data['rating']?.toDouble() ?? 0.0,
    totalCourses: data['totalCourses'] ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'bio': bio,
    'expertise': expertise,
    'linkedinUrl': linkedinUrl,
    'rating': rating,
    'totalCourses': totalCourses,
  };
}