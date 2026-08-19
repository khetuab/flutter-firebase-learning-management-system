import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/student_enrollment.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../controller/student_controller.dart';

class StudentDetailsScreen extends StatelessWidget {
  final StudentEnrollment enrollment;

  const StudentDetailsScreen({super.key, required this.enrollment});

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(enrollment.student.fullName),
        centerTitle: true,
        backgroundColor: isDark ? TColors.dark : TColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Info Card
            Card(
              color: isDark ? TColors.darkerGrey : TColors.light,
              child: Padding(
                padding: const EdgeInsets.all(TSizes.defaultSpace),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: enrollment.student.profilePicture != null
                          ? NetworkImage(enrollment.student.profilePicture!)
                          : null,
                      child: enrollment.student.profilePicture == null
                          ? Text(
                        enrollment.student.fullName
                            .split(' ')
                            .map((name) => name.isNotEmpty ? name[0] : '')
                            .join(),
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: TColors.white,
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(height: TSizes.spaceBtwnItems),
                    Text(
                      enrollment.student.fullName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      enrollment.student.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: TSizes.spaceBtwnItems),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildInfoTile(
                          context,
                          'Course',
                          enrollment.courseName,
                          Icons.school,
                        ),
                        _buildInfoTile(
                          context,
                          'Progress',
                          enrollment.progressPercentage,
                          Icons.trending_up,
                        ),
                        _buildInfoTile(
                          context,
                          'Status',
                          enrollment.status,
                          Icons.info_outline,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwnSections),

            // Actions Section
            Text(
              'Actions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: TColors.primary,
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwnItems),
            Wrap(
              spacing: TSizes.spaceBtwnItems,
              runSpacing: TSizes.spaceBtwnItems,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.message, size: TSizes.iconxs),
                  label: const Text('Send Message'),
                  onPressed: () {
                    _sendMessageToStudent();
                  },
                  backgroundColor: TColors.primary.withOpacity(0.2),
                ),
                ActionChip(
                  avatar: const Icon(Icons.assignment, size: TSizes.iconxs),
                  label: const Text('View Submissions'),
                  onPressed: () {
                    // Navigate to submissions screen
                  },
                  backgroundColor: TColors.primary.withOpacity(0.2),
                ),
                ActionChip(
                  avatar: const Icon(Icons.assignment_turned_in, size: TSizes.iconxs),
                  label: Text(enrollment.status == 'COMPLETED'
                      ? 'Mark Incomplete'
                      : 'Mark Complete'),
                  onPressed: () {
                    _toggleCompletionStatus();
                  },
                  backgroundColor: TColors.primary.withOpacity(0.2),
                ),
                if (enrollment.status != 'DROPPED')
                  ActionChip(
                    avatar: const Icon(Icons.person_remove, size: TSizes.iconxs),
                    label: const Text('Unenroll Student'),
                    onPressed: () {
                      _unenrollStudent();
                    },
                    backgroundColor: Colors.red.withOpacity(0.2),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      ) {
    return Column(
      children: [
        Icon(icon, color: TColors.primary, size: TSizes.iconmd),
        const SizedBox(height: TSizes.spaceBtwnItems / 2),
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _sendMessageToStudent() {
    // Implement message sending
    Get.snackbar(
      'Message Sent',
      'Message sent to ${enrollment.student.fullName}',
      backgroundColor: TColors.primary.withOpacity(0.8),
      colorText: TColors.white,
    );
  }

  void _toggleCompletionStatus() {
    final newStatus = enrollment.status == 'COMPLETED' ? 'ACTIVE' : 'COMPLETED';
    StudentController.instance.updateEnrollmentStatus(enrollment.id, newStatus);
    Get.snackbar(
      'Status Updated',
      'Student status changed to $newStatus',
      backgroundColor: TColors.primary.withOpacity(0.8),
      colorText: TColors.white,
    );
  }

  void _unenrollStudent() {
    Get.defaultDialog(
      title: 'Unenroll Student',
      middleText: 'Are you sure you want to unenroll ${enrollment.student.fullName} from ${enrollment.courseName}?',
      textConfirm: 'Yes',
      textCancel: 'No',
      confirmTextColor: TColors.white,
      buttonColor: TColors.primary,
      cancelTextColor: TColors.primary,
      onConfirm: () {
        StudentController.instance.updateEnrollmentStatus(enrollment.id, 'DROPPED');
        Get.back();
        Get.snackbar(
          'Student Unenrolled',
          '${enrollment.student.fullName} has been unenrolled',
          backgroundColor: TColors.primary.withOpacity(0.8),
          colorText: TColors.white,
        );
      },
    );
  }
}