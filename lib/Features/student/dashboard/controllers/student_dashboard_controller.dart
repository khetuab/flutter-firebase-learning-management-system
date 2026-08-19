import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/models/assignment.dart';
import 'package:learning_management_system/models/enrollment.dart';
import '../../../../models/app_user.dart';
import '../../../../models/course.dart';
import '../../../../models/messages.dart';
import '../../../instructor/announcement/models/announcement_model.dart';

class StudentDashboardController extends GetxController {
  static StudentDashboardController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Observables
  final Rx<AppUser> _student = AppUser.empty().obs;
  final RxList<Course> _enrolledCourses = <Course>[].obs;
  final RxList<Enrollment> _enrollments = <Enrollment>[].obs;
  final RxList<Message> _messages = <Message>[].obs;
  final RxList<Announcement> _announcements = <Announcement>[].obs;
  final GlobalKey<AnimatedListState> notificationListKey = GlobalKey<AnimatedListState>();
  final RxBool isLoading = false.obs;
  final RxInt unreadMessagesCount = 0.obs;
  final RxInt unreadAnnouncementsCount = 0.obs;

  // Getters
  AppUser get student => _student.value;
  List<Course> get enrolledCourses => _enrolledCourses;
  List<Enrollment> get enrollments => _enrollments;
  List<Message> get messages => _messages;
  List<Announcement> get announcements => _announcements;

  @override
  void onInit() {
    super.onInit();
    print('Initializing StudentDashboardController...');
    fetchStudentData();
    fetchEnrolledCourses();
    fetchMessages();
    fetchAnnouncements();
  }

  // Fetch student data
  Future<void> fetchStudentData() async {
    try {
      print('Fetching student data...');
      isLoading(true);
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        print('No user is currently logged in');
        return;
      }

      print('Fetching user document for ID: $userId');
      final userDoc = await _firestore.collection('Users').doc(userId).get();

      if (userDoc.exists) {
        print('User document found, parsing data...');
        _student.value = AppUser.fromSnapshot(userDoc as DocumentSnapshot<Map<String, dynamic>>);
        print('Student data loaded successfully: ${_student.value}');
      } else {
        print('No user document found for ID: $userId');
      }
    } catch (e) {
      print('Error fetching student data: $e');
      Get.snackbar('Error', 'Failed to fetch student data: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading(false);
      print('Finished fetching student data');
    }
  }

  Future<void> markAllMessagesAsRead() async {
    try {
      final batch = _firestore.batch();

      // Update all unread messages in Firestore
      for (var message in _messages.where((m) => !m.isRead)) {
        batch.update(
          _firestore.collection('messages').doc(message.id),
          {'isRead': true},
        );
      }

      await batch.commit();

      // Update local state
      _messages.value = _messages.map((m) => m.copyWith(isRead: true)).toList();
      unreadMessagesCount.value = 0;

      Get.snackbar('Success', 'All messages marked as read',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to mark messages as read: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      // Remove from Firestore
      await _firestore.collection('messages').doc(messageId).delete();

      // Remove from local state with animation
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        final removedMessage = _messages[index];
        _messages.removeAt(index);
        notificationListKey.currentState?.removeItem(
          index,
              (context, animation) => _buildRemovedItem(removedMessage, animation),
        );

        // Update unread count if needed
        if (!removedMessage.isRead) {
          unreadMessagesCount.value--;
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete message: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

// Add this helper method to your controller
  Widget _buildRemovedItem(Message message, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Card(
        margin: const EdgeInsets.all(8),
        color: Colors.red.withOpacity(0.2),
        child: ListTile(
          leading: const Icon(Icons.delete, color: Colors.red),
          title: Text('Message deleted',
              style: GoogleFonts.poppins(color: Colors.red)),
          subtitle: Text(message.content,
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
  // Fetch enrolled courses
  Future<void> fetchEnrolledCourses() async {
    try {
      print('Fetching enrolled courses...');
      isLoading(true);
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        print('No user is currently logged in');
        return;
      }

      print('Querying enrollments for user: $userId');
      final querySnapshot = await _firestore
          .collection('Enrollments')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'ACTIVE')
          .get();

      _enrollments.value = querySnapshot.docs
          .map((doc) => Enrollment.fromMap(doc.id, doc.data()))
          .toList();

      print('Found ${_enrollments.length} active enrollments');

      // Clear existing courses before adding new ones
      _enrolledCourses.clear();

      // Fetch course details for each enrollment
      for (var enrollment in _enrollments) {
        print('Fetching course details for enrollment: ${enrollment.courseId}');
        final courseDoc = await _firestore.collection('Courses').doc(enrollment.courseId).get();
        if (courseDoc.exists) {
          _enrolledCourses.add(Course.fromMap(courseDoc.id, courseDoc.data()!));
          print('Added course: ${courseDoc.id}');
        } else {
          print('Course document not found for ID: ${enrollment.courseId}');
        }
      }

      print('Total enrolled courses loaded: ${_enrolledCourses.length}');
    } catch (e) {
      print('Error fetching enrolled courses: $e');
      Get.snackbar('Error', 'Failed to fetch enrolled courses: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading(false);
      print('Finished fetching enrolled courses');
    }
  }

  // This pairs each course with its corresponding enrollment data
  List<Map<String, dynamic>> get pairedCourseData {
    print('Pairing course data...');
    final result = enrolledCourses.map((course) {
      final enrollment = enrollments.firstWhere(
            (e) => e.courseId == course.id,
        orElse: () => Enrollment(
          id: '',
          userId: '',
          courseId: course.id,
          progress: 0.0,
          status: 'ACTIVE',
          enrolledAt: DateTime.now(),
        ),
      );

      return {
        'course': course,
        'enrollment': enrollment
      };
    }).toList();

    print('Paired ${result.length} courses with their enrollments');
    return result;
  }

  // Fetch assignments from nested structure: Courses -> Modules -> Assignments
  Future<List<Assignment>> getUpcomingAssignments() async {
    try {
      print('Fetching upcoming assignments...');
      final courseIds = _enrollments.map((e) => e.courseId).toList();
      if (courseIds.isEmpty) {
        print('No enrolled courses found');
        return [];
      }

      print('Enrolled course IDs: $courseIds');
      final now = DateTime.now();
      print('Current time: $now');
      final assignments = <Assignment>[];

      for (var courseId in courseIds) {
        print('Fetching assignments for course: $courseId');

        // Try both paths - nested modules and direct assignments
        final assignmentsSnapshot = await _firestore
            .collection('Courses')
            .doc(courseId)
            .collection('Assignments') // Try direct assignments collection
            .where('dueDate', isGreaterThan: now)
            .orderBy('dueDate')
            .limit(5)
            .get();

        print('Found ${assignmentsSnapshot.docs.length} direct assignments');

        // If no direct assignments, try nested modules path
        if (assignmentsSnapshot.docs.isEmpty) {
          print('Trying nested modules path...');
          final modulesSnapshot = await _firestore
              .collection('Courses')
              .doc(courseId)
              .collection('Modules')
              .get();

          for (var moduleDoc in modulesSnapshot.docs) {
            final moduleAssignments = await _firestore
                .collection('Courses')
                .doc(courseId)
                .collection('Modules')
                .doc(moduleDoc.id)
                .collection('Assignments')
                .where('dueDate', isGreaterThan: now)
                .orderBy('dueDate')
                .limit(5)
                .get();

            print('Found ${moduleAssignments.docs.length} assignments in module ${moduleDoc.id}');
            assignments.addAll(moduleAssignments.docs
                .map((doc) => Assignment.fromMap(doc.id, doc.data())));
          }
        } else {
          assignments.addAll(assignmentsSnapshot.docs
              .map((doc) => Assignment.fromMap(doc.id, doc.data())));
        }
      }

      assignments.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final upcomingAssignments = assignments.take(5).toList();
      print('Final upcoming assignments count: ${upcomingAssignments.length}');
      return upcomingAssignments;
    } catch (e, stackTrace) {
      print('Error fetching assignments: $e');
      print('Stack trace: $stackTrace');
      Get.snackbar('Error', 'Failed to fetch assignments: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return [];
    }
  }

  Future<void> fetchMessages() async {
    try {
      print('Fetching messages...');
      isLoading(true);
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        print('No user is currently logged in');
        return;
      }

      print('Querying messages for user: $userId');
      final querySnapshot = await _firestore
          .collection('messages')
          .where('receiverId', isEqualTo: userId)
      //.orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      _messages.value = querySnapshot.docs
          .map((doc) => Message.fromMap(doc.id, doc.data()))
          .toList();

      print('Loaded ${_messages.length} messages');

      // Count unread messages - convert to List first
      unreadMessagesCount.value = _messages.where((m) => !m.isRead).toList().length;
      print('Found $unreadMessagesCount unread messages');
    } catch (e) {
      print('Error fetching messages: $e');
      Get.snackbar('Error', 'Failed to fetch messages: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading(false);
      print('Finished fetching messages');
    }
  }

  Future<void> fetchAnnouncements() async {
    try {
      print('Fetching announcements...');
      isLoading(true);
      final courseIds = _enrollments.map((e) => e.courseId).toList();
      if (courseIds.isEmpty) {
        print('No enrolled courses found');
        return;
      }

      print('Querying announcements for ${courseIds.length} courses');
      final querySnapshot = await _firestore
          .collection('announcements')
          .where('courseId', whereIn: courseIds)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();

      _announcements.value = querySnapshot.docs
          .map((doc) => Announcement.fromMap(doc.id, doc.data()))
          .toList();

      print('Loaded ${_announcements.length} announcements');

      // Count unread announcements - convert to List first
      unreadAnnouncementsCount.value = _announcements.where((a) => !a.isPublished).toList().length;
      print('Found $unreadAnnouncementsCount unread announcements');
    } catch (e) {
      print('Error fetching announcements: $e');
      Get.snackbar('Error', 'Failed to fetch announcements: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      isLoading(false);
      print('Finished fetching announcements');
    }
  }

  // Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      print('Marking message $messageId as read...');
      await _firestore
          .collection('messages')
          .doc(messageId)
          .update({'isRead': true});

      // Update local state
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(isRead: true);
        _messages.refresh();
        unreadMessagesCount.value--;
        print('Message marked as read successfully');
      } else {
        print('Message not found in local state');
      }
    } catch (e) {
      print('Error marking message as read: $e');
      Get.snackbar('Error', 'Failed to mark message as read: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  // Get course progress percentage
  double getCourseProgress(String courseId) {
    try {
      print('Getting progress for course: $courseId');
      final enrollment = enrollments.firstWhere((e) => e.courseId == courseId);
      print('Found progress: ${enrollment.progress}');
      return enrollment.progress;
    } catch (e) {
      print('Error getting course progress: $e');
      return 0.0;
    }
  }
}