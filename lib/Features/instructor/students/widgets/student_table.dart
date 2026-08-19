import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../models/student_enrollment.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../screens/student_details_screen.dart';

class StudentTable extends StatelessWidget {
  final List<StudentEnrollment> enrollments;

  const StudentTable({super.key, required this.enrollments});

  @override
  Widget build(BuildContext context) {
    final isDark = THelperFunctions.isDarkMode(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1024;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? TColors.dark : TColors.white,
        borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
        boxShadow: [
          BoxShadow(
            color: TColors.primary.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: screenWidth),
          child: DataTable(
            columnSpacing: isDesktop ? TSizes.spaceBtwnSections : TSizes.spaceBtwnItems,
            headingTextStyle: GoogleFonts.poppins(
              color: TColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            dataTextStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: isDark ? TColors.light : TColors.dark,
            ),
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Course')),
              DataColumn(label: Text('Progress')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Actions')),
            ],
            rows: enrollments.map((enrollment) {
              return DataRow(
                color: MaterialStateProperty.resolveWith<Color?>(
                      (Set<MaterialState> states) {
                    if (states.contains(MaterialState.hovered)) {
                      return TColors.primary.withOpacity(0.05);
                    }
                    return null;
                  },
                ),
                cells: [
                  DataCell(
                    Text(enrollment.student.fullName),
                    onTap: () => Get.to(() => StudentDetailsScreen(enrollment: enrollment)),
                  ),
                  DataCell(Text(enrollment.student.email)),
                  DataCell(Text(enrollment.courseName)),
                  DataCell(
                    Tooltip(
                      message: '${(enrollment.progress * 100).toStringAsFixed(1)}% complete',
                      child: SizedBox(
                        width: 130,
                        child: Stack(
                          children: [
                            LinearProgressIndicator(
                              value: enrollment.progress,
                              backgroundColor: isDark ? TColors.darkGrey : TColors.grey.withOpacity(0.3),
                              color: _getProgressColor(enrollment.progress),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            Positioned.fill(
                              child: Center(
                                child: Text(
                                  enrollment.progressPercentage,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? TColors.light : TColors.dark,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Chip(
                      label: Text(
                        enrollment.status,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getStatusColor(enrollment.status, isDark),
                        ),
                      ),
                      backgroundColor: _getStatusBackgroundColor(enrollment.status, isDark),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Iconsax.eye, size: TSizes.iconsm),
                          color: TColors.primary,
                          tooltip: 'View Details',
                          onPressed: () => Get.to(() => StudentDetailsScreen(enrollment: enrollment)),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }


  Color _getProgressColor(double progress) {
    if (progress < 0.3) return Colors.redAccent;
    if (progress < 0.7) return Colors.orangeAccent;
    return TColors.primary;
  }

  Color _getStatusColor(String status, bool isDark) {
    switch (status) {
      case 'ACTIVE':
        return TColors.primary;
      case 'COMPLETED':
      case 'DROPPED':
        return TColors.white;
      default:
        return isDark ? TColors.light : TColors.dark;
    }
  }

  Color _getStatusBackgroundColor(String status, bool isDark) {
    switch (status) {
      case 'ACTIVE':
        return TColors.primary.withOpacity(0.15);
      case 'COMPLETED':
        return Colors.green.withOpacity(0.7);
      case 'DROPPED':
        return Colors.red.withOpacity(0.7);
      default:
        return isDark ? TColors.darkGrey : TColors.grey;
    }
  }
}