import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'dart:convert' show utf8;
import 'dart:html' as html;


import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../data/data_repositories/user_repository.dart';
import '../../../../models/student_enrollment.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';
import '../controller/student_controller.dart';
import '../widgets/student_table.dart';
import 'enrollment_filter.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final studentController = Get.put(StudentController());
  final dashboardController = Get.find<DashboardController>();
  final searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? selectedCourseId;
  String? selectedProgress;
  String searchQuery = '';
  String? instructorId;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeScreen();
    });
  }

  Future<void> _initializeScreen() async {
    try {
      final authRepo = Get.find<AuthenticationRepository>();
      authRepo.pauseRedirects();

      final currentUser = await UserRepository.instance.fetchUserDetails();
      final userRole = currentUser.role?.toUpperCase();

      if (userRole != 'INSTRUCTOR' && userRole != 'TEACHER') {
        errorMessage = 'Access denied: User is not an instructor';
        return;
      }

      instructorId = currentUser.id;
      setState(() {});
    } catch (e) {
      errorMessage = 'Initialization failed: ${e.toString()}';
    } finally {
      setState(() {
        isLoading = false;
      });
      Get.find<AuthenticationRepository>().resumeRedirects();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    if (isLoading) return _buildLoadingState();
    if (errorMessage != null) return _buildErrorState();

    return Obx(() {
      final user = dashboardController.appUser.value;
      if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

      return Scaffold(
        backgroundColor: Colors.white,
        key: _scaffoldKey,
        drawer: isDesktop ? null : TeacherSidebar(user: dashboardController.appUser.value!),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isDesktop)
              SizedBox(
                width: 280,
                child: Container(
                  color: Colors.white,
                  child: TeacherSidebar(user: dashboardController.appUser.value!),
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: TColors.white,
                      border: Border(
                        bottom: BorderSide(color: isDark ? TColors.darkGrey : TColors.grey, width: 1),
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? TSizes.spaceBtwnSections : TSizes.defaultSpace,
                    ),
                    child: Row(
                      children: [
                        if (!isDesktop)
                          IconButton(
                            icon: Icon(Icons.menu, color: TColors.primary),
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                        if (isDesktop)
                          Text(
                            'Student Management',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: TColors.primary,
                            ),
                          ),
                        const Spacer(),
                        SizedBox(
                          width: isDesktop ? 400 : 250,
                          child: TextField(
                            controller: searchController,
                            style: GoogleFonts.poppins(color: TColors.primary),
                            decoration: InputDecoration(
                              hintText: 'Search students...',
                              hintStyle: GoogleFonts.poppins(color: TColors.primary.withOpacity(0.6)),
                              prefixIcon: Icon(Icons.search, color: TColors.primary),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
                              ),
                              filled: true,
                              fillColor: TColors.white,
                            ),
                            onChanged: (value) => setState(() => searchQuery = value),
                          ),
                        ),
                        const SizedBox(width: TSizes.spaceBtwnItems),
                        IconButton(
                          icon: Icon(Icons.filter_list, color: TColors.primary),
                          onPressed: _showFilterBottomSheet,
                          tooltip: 'Filter students',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(isDesktop ? TSizes.spaceBtwnSections : TSizes.defaultSpace),
                      child: Column(
                        children: [
                          if (isDesktop) _buildStatsCards(),
                          Expanded(
                            child: FutureBuilder<List<StudentEnrollment>>(
                              future: studentController.fetchEnrollments(instructorId ?? ''),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Center(child: CircularProgressIndicator());
                                }
                                if (snapshot.hasError) {
                                  return _buildErrorWidget(snapshot.error.toString());
                                }
                                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                  return _buildEmptyState();
                                }
                                final filteredEnrollments = studentController.filterEnrollments(
                                  enrollments: snapshot.data!,
                                  courseId: selectedCourseId,
                                  progressFilter: selectedProgress,
                                  searchQuery: searchQuery,
                                );
                                return StudentTable(enrollments: filteredEnrollments);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: TColors.primary,
          onPressed: instructorId != null ? _exportStudentData : null,
          child: const Icon(Icons.download, color: TColors.white),
        ),
      );
    });
  }


  Widget _buildLoadingState() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('Loading instructor data...', style: Get.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Error', style: Get.textTheme.headlineMedium),
        backgroundColor: TColors.primary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _initializeScreen,
              child: const Text('Retry'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error loading students: $error'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('No students found'),
          SizedBox(height: 10),
          Text('You currently have no enrolled students', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Container(
      padding: const EdgeInsets.only(bottom: TSizes.spaceBtwnSections),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Total Students', '124', Icons.people)),
          const SizedBox(width: TSizes.spaceBtwnItems),
          Expanded(child: _buildStatCard('Active Courses', '5', Icons.school)),
          const SizedBox(width: TSizes.spaceBtwnItems),
          Expanded(child: _buildStatCard('Assignments', '23', Icons.assignment)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    final isDark = THelperFunctions.isDarkMode(Get.context!);

    return Card(
      elevation: 0,
      color: isDark ? TColors.darkerGrey : TColors.light,
      child: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: TColors.primary),
            const SizedBox(height: TSizes.sm),
            Text(
              value,
              style: Get.textTheme.headlineSmall?.copyWith(
                color: TColors.primary,
              ),
            ),
            Text(
              title,
              style: Get.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        decoration: BoxDecoration(
          color: THelperFunctions.isDarkMode(Get.context!) ? TColors.dark : TColors.light,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(TSizes.borderradiuslg),
            topRight: Radius.circular(TSizes.borderradiuslg),
          ),
        ),
        child: EnrollmentFilter(
          onCourseSelected: (courseId) {
            setState(() {
              selectedCourseId = courseId;
            });
            Get.back();
          },
          onProgressSelected: (progress) {
            setState(() {
              selectedProgress = progress;
            });
            Get.back();
          },
        ),
      ),
    );
  }

  Future<void> _exportStudentData() async {
    try {
      if (instructorId == null) {
        throw 'Instructor ID is null';
      }

      Get.snackbar(
        'Export Started',
        'Preparing student data for export...',
        backgroundColor: TColors.primary.withOpacity(0.8),
        colorText: TColors.white,
      );

      final enrollments = await studentController.fetchEnrollments(instructorId!);

      if (enrollments.isEmpty) {
        Get.snackbar(
          'No Data',
          'No student records found to export',
          backgroundColor: Colors.orange,
          colorText: TColors.white,
        );
        return;
      }

      final List<List<dynamic>> csvData = [];
      csvData.add([
        'Student ID', 'Student Name', 'Student Email',
        'Course Name', 'Enrollment Date', 'Progress',
        'Status', 'Completion Date'
      ]);

      for (final enrollment in enrollments) {
        csvData.add([
          enrollment.student.id,
          enrollment.student.fullName,
          enrollment.student.email,
          enrollment.courseName,
          DateFormat('yyyy-MM-dd').format(enrollment.enrolledAt),
          '${(enrollment.progress * 100).toStringAsFixed(1)}%',
          enrollment.status,
          enrollment.completedAt != null
              ? DateFormat('yyyy-MM-dd').format(enrollment.completedAt!)
              : 'N/A'
        ]);
      }

      const ListToCsvConverter converter = ListToCsvConverter();
      final String csv = converter.convert(csvData);

      final bytes = utf8.encode(csv);
      final blob = html.Blob([bytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'student_enrollments_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv')
        ..click();

      html.Url.revokeObjectUrl(url);

      Get.snackbar(
        'Export Complete',
        'Student data downloaded successfully',
        backgroundColor: Colors.green,
        colorText: TColors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Export Failed',
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: TColors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }
}