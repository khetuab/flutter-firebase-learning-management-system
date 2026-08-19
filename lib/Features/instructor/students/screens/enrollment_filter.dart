import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class EnrollmentFilter extends StatelessWidget {
  final Function(String?) onCourseSelected;
  final Function(String?) onProgressSelected;

  const EnrollmentFilter({
    super.key,
    required this.onCourseSelected,
    required this.onProgressSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Filter Students',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: TColors.primary,
          ),
        ),
        const SizedBox(height: TSizes.spaceBtwnSections),

        // Course Filter
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: 'Filter by Course',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
            ),
            filled: true,
            fillColor: isDark ? TColors.darkerGrey : TColors.light,
          ),
          items: [
            // In a real app, these would come from the instructor's courses
            const DropdownMenuItem(value: null, child: Text('All Courses')),
            const DropdownMenuItem(value: 'course1', child: Text('Flutter Basics')),
            const DropdownMenuItem(value: 'course2', child: Text('Advanced UI/UX')),
            const DropdownMenuItem(value: 'course3', child: Text('Firebase Backend')),
          ],
          onChanged: onCourseSelected,
        ),
        const SizedBox(height: TSizes.spaceBtwnInputFields),

        // Progress Filter
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: 'Filter by Progress',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
            ),
            filled: true,
            fillColor: isDark ? TColors.darkerGrey : TColors.light,
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('All Progress')),
            DropdownMenuItem(value: 'Not started', child: Text('Not Started')),
            DropdownMenuItem(value: 'In progress', child: Text('In Progress')),
            DropdownMenuItem(value: 'Completed', child: Text('Completed')),
          ],
          onChanged: onProgressSelected,
        ),
        const SizedBox(height: TSizes.spaceBtwnSections),

        // Apply Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              padding: const EdgeInsets.symmetric(vertical: TSizes.md),
            ),
            child: const Text('Apply Filters', style: TextStyle(color: TColors.white)),
          ),
        ),
      ],
    );
  }
}