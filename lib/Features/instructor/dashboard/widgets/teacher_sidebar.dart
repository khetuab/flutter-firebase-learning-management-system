import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/authentication/controllers/login/login_controller.dart';
import 'package:learning_management_system/Features/instructor/certificate/screens/certificate_generator_screen.dart';
import 'package:learning_management_system/Features/instructor/dashboard/screens/dashboard_screen.dart';
import 'package:learning_management_system/data/data_repositories/authentication_repository.dart';
// Import other screen classes as needed
// import 'package:learning_management_system/Features/instructor/courses/screens/courses_screen.dart';
// import 'package:learning_management_system/Features/instructor/students/screens/students_screen.dart';
// import 'package:learning_management_system/Features/instructor/grading/screens/grading_screen.dart';
// import 'package:learning_management_system/Features/instructor/announcements/screens/announcements_screen.dart';
// import 'package:learning_management_system/Features/instructor/reports/screens/reports_screen.dart';
// import 'package:learning_management_system/Features/instructor/settings/screens/settings_screen.dart';

import '../../../../models/app_user.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../announcement/screens/announcement_list_screen.dart';
import '../../assessment/widgets/grading_screen.dart';
import '../../course/screens/course_list_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../students/screens/student_management_screen.dart';

class TeacherSidebar extends StatelessWidget {
  final AppUser user;
  const TeacherSidebar({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 280, // Fixed width for better consistency
      elevation: 0,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(TSizes.borderradiuslg)),
      ),
      child: Column(
        children: [
          /// Profile Header
          /// Profile Header - Modern Design
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TSizes.defaultSpace,
              vertical: TSizes.spaceBtwnSections,
            ),
            decoration: BoxDecoration(
              color: TColors.primary,
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(TSizes.borderradiuslg),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar with white border
                Container(
                  padding: const EdgeInsets.all(2), // Border width
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white,
                    backgroundImage: user.profilePicture != null &&
                        user.profilePicture!.isNotEmpty
                        ? NetworkImage(user.profilePicture!)
                        : const AssetImage('assets/images/content/default-image-icon.png')
                    as ImageProvider,
                  ),
                ),
                const SizedBox(height: TSizes.spaceBtwnItems),

                // User Name
                Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // User Email
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: TSizes.spaceBtwnItems / 2),
              ],
            ),
          ),

          /// Navigation Menu
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  _buildNavItem(
                    context,
                    icon: Icons.dashboard_outlined,
                    activeIcon: Icons.dashboard,
                    label: "Dashboard",
                    onTap: () => Get.to(() => TeacherDashboardScreen()),
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.menu_book_outlined,
                    activeIcon: Icons.menu_book,
                    label: "My Courses",
                    onTap: () => Get.to(() => CourseListScreen()), // Replace with actual CoursesScreen
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.people_outlined,
                    activeIcon: Icons.people,
                    label: "Students",
                    onTap: () => Get.to(() => StudentManagementScreen()), // Replace with actual StudentsScreen
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.assignment_outlined,
                    activeIcon: Icons.assignment,
                    label: "Certificate",
                    onTap: () => Get.to(() => CertificateGeneratorScreen()), // Replace with actual GradingScreen
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.campaign_outlined,
                    activeIcon: Icons.campaign,
                    label: "Announcements",
                    onTap: () => Get.to(() => AnnouncementListScreen()), // Replace with actual AnnouncementsScreen
                  ),
                  _buildNavItem(
                    context,
                    icon: Icons.analytics_outlined,
                    activeIcon: Icons.analytics,
                    label: "Reports",
                    onTap: () => Get.to(() => ReportsScreen()), // Replace with actual ReportsScreen
                  ),
                  // const SizedBox(height: TSizes.spaceBtwnSections),
                  // _buildNavItem(
                  //   context,
                  //   icon: Icons.settings_outlined,
                  //   activeIcon: Icons.settings,
                  //   label: "Settings",
                  //   onTap: () => Get.to(() => SettingsScreen()), // Replace with actual SettingsScreen
                  // ),
                ],
              ),
            ),
          ),

          /// Logout Button
          Padding(
            padding: const EdgeInsets.all(TSizes.defaultSpace),
            child: Column(
              children: [
                const Divider(),
                const SizedBox(height: TSizes.spaceBtwnItems),
                _buildNavItem(
                  context,
                  icon: Icons.logout,
                  label: "Logout",
                  isLogout: true,
                  onTap: () => AuthenticationRepository.instance.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, {
        required IconData icon,
        IconData? activeIcon,
        required String label,
        bool isLogout = false,
        VoidCallback? onTap,
      }) {
    final isActive = false; // Remove route-based active detection since we're using direct navigation

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? TColors.primary.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(TSizes.borderradiusmd),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon, // Use the regular icon since we removed active state detection
          color: isLogout
              ? TColors.error
              : TColors.darkerGrey,
          size: 24,
        ),
        title: Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: isLogout
                ? TColors.error
                : TColors.dark,
            fontWeight: FontWeight.w500,
          ),
        ),
        horizontalTitleGap: 4,
        minLeadingWidth: 24,
        onTap: onTap,
      ),
    );
  }
}