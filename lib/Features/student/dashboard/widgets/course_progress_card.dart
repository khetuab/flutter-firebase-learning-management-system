import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/course.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class CourseProgressCard extends StatelessWidget {
  final Course course;

  const CourseProgressCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
        onTap: () {
          // Navigate to course details
        },
        child: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(TSizes.cardRadiusmd),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: course.thumbnailUrl.isNotEmpty
                      ? Image.network(
                    course.thumbnailUrl,
                    fit: BoxFit.cover,
                  )
                      : Container(
                    color: TColors.primary.withOpacity(0.1),
                    child: Center(
                      child: Icon(
                        Icons.menu_book,
                        size: 48,
                        color: TColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnItems),

              // Course Title
              Text(
                course.title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: TColors.primary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: TSizes.spaceBtwnItems / 2),

              // Instructor
              Text(
                'By ${course.instructorId}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: TColors.darkerGrey,
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnItems),

              // Progress Bar
              LinearProgressIndicator(
                value: (course.progress ?? 0) / 100,
                minHeight: 8,
                backgroundColor: TColors.light,
                color: TColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(height: TSizes.spaceBtwnItems / 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${course.progress?.toStringAsFixed(1) ?? 0}% Complete',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: TColors.primary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Continue learning
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                    ),
                    child: Text(
                      'Continue',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}