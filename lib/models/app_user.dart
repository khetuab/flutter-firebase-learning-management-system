import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/formatters/formatter.dart';

class AppUser {
  final String id;
  String firstName;
  String lastName;
  final String userName;
  final String email;
  final String role; // 'ADMIN', 'INSTRUCTOR', 'STUDENT'
  String? profilePicture;
  String? phoneNumber;
  String language;
  bool isActive;
  DateTime lastLogin;
  DateTime createdAt;

  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.email,
    required this.role,
    this.profilePicture,
    this.phoneNumber,
    required this.language,
    required this.isActive,
    required this.lastLogin,
    required this.createdAt,
  });

  // 🧾 Computed properties
  String get fullName => '$firstName $lastName';

  String get formattedPhoneNo =>
      phoneNumber != null ? TFormatter.formatPhoneNumber(phoneNumber!) : '';

  static List<String> nameParts(String fullName) => fullName.split(' ');

  static String generateUsername(String fullName) {
    final parts = fullName.split(" ");
    final first = parts[0].toLowerCase();
    final last = parts.length > 1 ? parts[1].toLowerCase() : '';
    return "stud_${first}_$last";
  }

  // 🛠️ Empty instance
  static AppUser empty() => AppUser(
    id: '',
    firstName: '',
    lastName: '',
    userName: '',
    email: '',
    role: '',
    profilePicture: '',
    phoneNumber: '',
    language: '',
    isActive: false,
    lastLogin: DateTime.fromMillisecondsSinceEpoch(0),
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
  );

  // 🔁 From Firestore snapshot
  factory AppUser.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data != null) {
      return AppUser(
        id: document.id,
        firstName: data['firstName'] ?? '',
        lastName: data['lastName'] ?? '',
        userName: data['userName'] ?? '',
        email: data['email'] ?? '',
        role: data['role'] ?? '',
        profilePicture: data['profilePicture'],
        phoneNumber: data['phoneNumber'],
        language: data['language'] ?? 'en',
        isActive: data['isActive'] ?? false,
        lastLogin: _parseTimestampOrString(data['lastLogin']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        createdAt: _parseTimestampOrString(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    } else {
      return AppUser.empty();
    }
  }

  // 🔁 To Firestore map
  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'userName': userName,
    'email': email,
    'role': role,
    'profilePicture': profilePicture ?? '',
    'phoneNumber': phoneNumber ?? '',
    'language': language,
    'isActive': isActive,
    // Store as Firestore Timestamp for better consistency
    'lastLogin': Timestamp.fromDate(lastLogin),
    'createdAt': Timestamp.fromDate(createdAt),
  };

  // Static helper to parse Timestamp or String to DateTime
  static DateTime? _parseTimestampOrString(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}