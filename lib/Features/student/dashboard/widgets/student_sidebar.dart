import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';

import '../../../../utils/helper/helper_functions.dart';
import '../controllers/student_dashboard_controller.dart';
class StudentSidebar extends StatelessWidget {
  const StudentSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StudentDashboardController>();
    final dark = THelperFunctions.isDarkMode(context);
    final textColor = dark ? TColors.white : TColors.dark;

    return Drawer(
      width: 280, // Fixed width for better consistency
      elevation: 0,
      backgroundColor: dark ? TColors.dark : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Obx(() {
        return Column(
          children: [
            // Header with user profile
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TSizes.defaultSpace,
                vertical: TSizes.defaultSpace * 1.5,
              ),
              decoration: BoxDecoration(
                color: TColors.primary,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar with shadow
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: Colors.white,
                      child: controller.student.profilePicture != null &&
                          controller.student.profilePicture!.isNotEmpty
                          ? ClipOval(
                        child: Image.network(
                          controller.student.profilePicture!,
                          fit: BoxFit.cover,
                          width: 84,
                          height: 84,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildInitialAvatar(controller, context),
                        ),
                      )
                          : _buildInitialAvatar(controller, context),
                    ),
                  ),
                  const SizedBox(height: TSizes.md),

                  // User name with proper text styling
                  Text(
                    controller.student.fullName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Email with subtle styling
                  Text(
                    controller.student.email,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: TSizes.sm),

                  // Student badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: TSizes.sm,
                      vertical: TSizes.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(TSizes.sm),
                    ),
                    child: Text(
                      'STUDENT',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: TSizes.md),
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.dashboard_outlined,
                    title: 'Dashboard',
                    onTap: () => _navigateTo('/student-dashboard'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.school_outlined,
                    title: 'My Courses',
                    badgeCount: controller.enrolledCourses.length,
                    onTap: () => _navigateTo('/student-courses'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.quiz_outlined,
                    title: 'Quizzes',
                    onTap: () => _navigateTo('/student-quizzes'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.assignment_outlined,
                    title: 'Assignments',
                    badgeCount: 3, // Replace with actual count
                    onTap: () => _navigateTo('/student-assignments'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.workspace_premium_outlined,
                    title: 'Certificates',
                    onTap: () => _navigateTo('/student-certificates'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.forum_outlined,
                    title: 'Discussion Forum',
                    onTap: () => _navigateTo('/student-forum'),
                  ),

                  const Divider(
                    height: 20,
                    thickness: 1,
                    indent: TSizes.defaultSpace,
                    endIndent: TSizes.defaultSpace,
                    color: Colors.grey,
                  ),

                  _buildMenuItem(
                    context,
                    icon: Icons.person_outline,
                    title: 'Profile',
                    onTap: () => _navigateTo('/student-profile'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => _navigateTo('/student-settings'),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.logout_outlined,
                    title: 'Logout',
                    isLogout: true,
                    onTap: () => _logout(context),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInitialAvatar(StudentDashboardController controller, BuildContext context) {
    return Text(
      controller.student.fullName.isNotEmpty
          ? controller.student.fullName[0].toUpperCase()
          : 'U',
      style: GoogleFonts.poppins(
        color: TColors.primary,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        int? badgeCount,
        bool isLogout = false,
        required VoidCallback onTap,
      }) {
    final dark = THelperFunctions.isDarkMode(context);
    final isActive = ModalRoute.of(context)?.settings.name?.contains(title.toLowerCase().replaceAll(' ', '')) ?? false;
    final iconColor = isLogout
        ? Colors.red
        : isActive
        ? TColors.primary
        : dark
        ? TColors.light
        : TColors.darkGrey;
    final textColor = isLogout
        ? Colors.red
        : isActive
        ? TColors.primary
        : dark
        ? TColors.light
        : TColors.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? TColors.primary.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(TSizes.sm),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: iconColor, size: 22),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: textColor,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        trailing: badgeCount != null && badgeCount > 0
            ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: TColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            badgeCount.toString(),
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        )
            : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        horizontalTitleGap: 8,
        minLeadingWidth: 24,
        onTap: onTap,
      ),
    );
  }

  void _navigateTo(String route) {
    Navigator.pop(Get.context!); // Close the drawer
    Get.toNamed(route);
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: TColors.dark),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close drawer
              // Implement logout logic here
            },
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TSizes.md),
        ),
      ),
    );
  }
}