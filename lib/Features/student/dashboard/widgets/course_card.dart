import 'package:flutter/material.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';

import '../../../../models/course.dart';
import '../../../../models/enrollment.dart';
import '../../../../utils/helper/helper_functions.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final Enrollment enrollment;

  const CourseCard({
    super.key,
    required this.course,
    required this.enrollment,
  });

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);
    final progress = enrollment.progress.clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
        color: dark ? TColors.darkerGrey : Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 2)
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail with error handling
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(TSizes.cardRadiuslg)),
            child: Container(
              height: 120,
              width: double.infinity,
              child: Image.network(
                course.thumbnailUrl.isNotEmpty
                    ? course.thumbnailUrl
                    : 'https://via.placeholder.com/300x150?text=${course.title}',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: TColors.primary.withOpacity(0.1),
                  alignment: Alignment.center,
                  child: const Icon(Icons.school, size: 40, color: TColors.primary),
                ),
              ),
            ),
          ),

          // Course Info
          Padding(
            padding: const EdgeInsets.all(TSizes.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Course Title
                Text(
                  course.title,
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: TSizes.xs),

                // Category
                Text(
                  course.category.isNotEmpty ? course.category : 'General',
                  style: Theme.of(context).textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: TSizes.sm),

                // Progress Bar
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: dark ? TColors.darkGrey : TColors.grey,
                  valueColor: const AlwaysStoppedAnimation(TColors.primary),
                  minHeight: 6,
                ),
                const SizedBox(height: TSizes.sm),

                // Progress and Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% Complete',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    ElevatedButton(
                      onPressed: () => _handleCourseTap(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: TSizes.sm),
                        backgroundColor: TColors.primary,
                      ),
                      child: Text(progress > 0 ? 'Continue' : 'Start'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleCourseTap(BuildContext context) {
    // Navigate to course details
  }
}