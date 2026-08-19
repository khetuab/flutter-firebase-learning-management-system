import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learning_management_system/Features/instructor/announcement/screens/announcement_list_screen.dart';
import '../../../../data/data_repositories/user_repository.dart';
import '../../../../models/app_user.dart';
import '../../assessment/screens/assessment_list_screen.dart';
import '../../course/screens/course_list_screen.dart';
import '../../reports/screens/reports_screen.dart';
import 'dashboard_repo.dart';


class DashboardController extends GetxController {
  // 🔌 Repositories
  final DashboardRepository _dashboardRepo = DashboardRepository();
  final UserRepository _userRepo = UserRepository.instance;

  // 👤 Logged-in Firebase user
  final firebaseUser = FirebaseAuth.instance.currentUser;

  // 👨‍🏫 Loaded AppUser object
  final Rx<AppUser?> appUser = Rx<AppUser?>(null);
  //AppUser get appUser => _appUser.value ?? AppUser.empty();

  // 📊 Dashboard Stats
  final totalCourses = 0.obs;
  final totalStudents = 0.obs;
  final avgCompletionRate = 0.0.obs;
  final pendingAssignments = 0.obs;

  // 📝 Recent Activities
  final recentActivities = <ActivityModel>[].obs;

  // 📍 Lifecycle
  @override
  void onInit() {
    super.onInit();
    loadUserData();
    loadDashboardData();
  }

  Future<void> loadUserData() async {
    try {
      final user = await _dashboardRepo.fetchLoggedInUser();
      if (user != null) {
        appUser.value = user;
      } else {
        print('User data is null.');
        Get.snackbar('Error', 'User data not found.');
      }
    } catch (e, stacktrace) {
      print('Failed to load user data: $e');
      print(stacktrace);
      Get.snackbar('Error', 'Failed to load user data: $e');
    }
  }

  /// 🚀 Load user info + stats + activity
  Future<void> loadDashboardData() async {
    try {
      if (firebaseUser == null) throw 'No user found';

      // Fetch full AppUser model
      final userDetails = await _userRepo.fetchUserDetails();
      appUser.value = userDetails;

      // Fetch stats
      totalCourses.value = await _dashboardRepo.fetchTotalCourses();
      totalStudents.value = await _dashboardRepo.fetchTotalStudents();
      avgCompletionRate.value = await _dashboardRepo.fetchAverageCompletionRate();
      pendingAssignments.value = await _dashboardRepo.fetchPendingAssignments();
      recentActivities.value = await _dashboardRepo.fetchRecentActivities();

    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard: $e');
    }
  }

  /// ➕ Add Course
  void onAddCourse() => Get.to(()=> CourseListScreen());

  /// 🧾 Grade Submissions
  void onGradeSubmissions() => Get.to(()=> AssessmentListScreen());

  /// 📢 Send Announcement
  void onSendAnnouncement() => Get.to(()=> AnnouncementListScreen());

  /// 📊 View Reports
  void onViewReports() => Get.to(()=> ReportsScreen());

  /// 🔚 Logout
  void logout() async {
    try {
      // Sign out from Firebase
      await FirebaseAuth.instance.signOut();

      // Optional: Clear any cached GetX instances or user data
      Get.deleteAll(force: true); // forcefully removes all controllers

      // Navigate to login page
      Get.offAllNamed('/login');
    } catch (e) {
      print('Logout failed: $e');
      Get.snackbar('Error', 'Logout failed. Please try again.');
    }
  }
}
class ActivityModel {
  final String title;
  final String timeAgo;

  ActivityModel({required this.title, required this.timeAgo});

  factory ActivityModel.fromMap(Map<String, dynamic> data) {
    return ActivityModel(
      title: data['title'] ?? '',
      timeAgo: data['timeAgo'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'timeAgo': timeAgo,
    };
  }
}