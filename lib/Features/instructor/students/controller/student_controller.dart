import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../models/app_user.dart';
import '../../../../models/student_enrollment.dart';

class StudentController extends GetxController {
  static StudentController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all enrollments for instructor's courses
  Future<List<StudentEnrollment>> fetchEnrollments(String instructorId) async {
    try {
      // First get all courses by this instructor
      final coursesQuery = await _firestore
          .collection('Courses')
          .where('instructorId', isEqualTo: instructorId)
          .get();

      if (coursesQuery.docs.isEmpty) return [];

      final enrollments = <StudentEnrollment>[];

      for (final courseDoc in coursesQuery.docs) {
        final enrollmentsQuery = await _firestore
            .collection('Enrollments')
            .where('courseId', isEqualTo: courseDoc.id)
            .get();

        for (final enrollmentDoc in enrollmentsQuery.docs) {
          // Get student details
          final studentDoc = await _firestore
              .collection('Users')
              .doc(enrollmentDoc.data()['userId'])
              .get();

          final student = AppUser.fromSnapshot(studentDoc);

          enrollments.add(StudentEnrollment.fromFirestore(
            enrollmentDoc,
            student,
            courseDoc.data()['title'] ?? 'Untitled Course',
          ));
        }
      }

      return enrollments;
    } catch (e) {
      throw 'Failed to fetch enrollments: $e';
    }
  }

  // Filter enrollments
  List<StudentEnrollment> filterEnrollments({
    required List<StudentEnrollment> enrollments,
    String? courseId,
    String? progressFilter,
    String searchQuery = '',
  }) {
    return enrollments.where((enrollment) {
      // Course filter
      final courseMatch = courseId == null || enrollment.courseId == courseId;

      // Progress filter
      bool progressMatch = true;
      if (progressFilter == 'Not started') {
        progressMatch = enrollment.progress == 0;
      } else if (progressFilter == 'In progress') {
        progressMatch = enrollment.progress > 0 && enrollment.progress < 1;
      } else if (progressFilter == 'Completed') {
        progressMatch = enrollment.progress >= 1;
      }

      // Search filter
      final searchMatch =
          enrollment.student.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
              enrollment.student.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
              enrollment.courseName.toLowerCase().contains(searchQuery.toLowerCase());

      return courseMatch && progressMatch && searchMatch;
    }).toList();
  }

  // Update enrollment status
  Future<void> updateEnrollmentStatus(String enrollmentId, String status) async {
    try {
      await _firestore.collection('Enrollments').doc(enrollmentId).update({
        'status': status,
        if (status == 'COMPLETED') 'completedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Failed to update enrollment status: $e';
    }
  }

  // Send message to students
  Future<void> sendMessageToStudents({
    required List<String> studentIds,
    required String message,
    required String subject,
  }) async {
    try {
      final batch = _firestore.batch();
      final messagesRef = _firestore.collection('Messages');

      for (final studentId in studentIds) {
        final docRef = messagesRef.doc();
        batch.set(docRef, {
          'senderId': 'instructor',
          'receiverId': studentId,
          'subject': subject,
          'message': message,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    } catch (e) {
      throw 'Failed to send messages: $e';
    }
  }
}