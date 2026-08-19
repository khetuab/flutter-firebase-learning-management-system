import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class CourseOverviewHeader extends StatelessWidget {
  final String courseTitle;
  final String instructorName;
  final String courseDescription;
  final double progress;
  final bool dark;

  const CourseOverviewHeader({
    super.key,
    required this.courseTitle,
    required this.instructorName,
    required this.courseDescription,
    required this.progress,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercentage = (progress * 100).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Course Title
        Text(
          courseTitle,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.sm),

        // Instructor Name
        if (instructorName.isNotEmpty)
          Text(
            instructorName,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: dark ? TColors.lightGrey : TColors.darkGrey,
            ),
          ),
        const SizedBox(height: TSizes.sm),

        // Course Description
        if (courseDescription.isNotEmpty)
          Text(
            courseDescription,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: dark ? TColors.lightGrey : TColors.darkGrey,
            ),
          ),
        const SizedBox(height: TSizes.sm),

        // Progress Indicator
        LinearProgressIndicator(
          value: progress,
          backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
          color: TColors.primary,
          minHeight: 6,
        ),
        const SizedBox(height: TSizes.sm),

        // Progress Text and View Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$progressPercentage% Complete',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: dark ? TColors.lightGrey : TColors.darkGrey,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigation handled by parent widget
              },
              child: Text(
                'View Progress',
                style: GoogleFonts.poppins(
                  color: TColors.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}