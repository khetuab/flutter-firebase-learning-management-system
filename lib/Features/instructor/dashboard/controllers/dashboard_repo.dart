import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../../models/app_user.dart';
import 'dashboard_controller.dart';

class DashboardRepository extends GetxController {
  static DashboardRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<AppUser?> fetchLoggedInUser() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return null;

    final doc = await _db.collection('Users').doc(currentUser.uid).get();
    if (!doc.exists) return null;

    return AppUser.fromSnapshot(doc);
  }

  Future<int> fetchTotalCourses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 8; // Sample data
  }

  Future<int> fetchInstructorName() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 8; // Sample data
  }

  Future<int> fetchTotalStudents() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 320;
  }

  Future<double> fetchAverageCompletionRate() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 86.5;
  }

  Future<int> fetchPendingAssignments() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 12;
  }

  Future<List<ActivityModel>> fetchRecentActivities() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      ActivityModel(title: "Student Ali enrolled in Flutter Course", timeAgo: "5m ago"),
      ActivityModel(title: "Assignment 2 submitted by John", timeAgo: "1h ago"),
      ActivityModel(title: "Course \"UI Design\" updated", timeAgo: "3h ago"),
      ActivityModel(title: "New discussion in Web Dev Course", timeAgo: "5h ago"),
    ];
  }
}