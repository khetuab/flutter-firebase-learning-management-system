import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';

import '../../../../models/assignment.dart';
import '../controllers/student_dashboard_controller.dart';

class UpcomingAssignments extends StatelessWidget {
  const UpcomingAssignments({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StudentDashboardController>();

    return FutureBuilder<List<Assignment>>(
      future: controller.getUpcomingAssignments(),
      builder: (context, snapshot) {
        // Show loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show error state
        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(TSizes.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 40),
                const SizedBox(height: TSizes.md),
                Text(
                  'Failed to load assignments',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.red),
                ),
                Text(
                  snapshot.error.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }

        // Show empty state
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(TSizes.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Icon(Icons.assignment_outlined, color: Colors.grey, size: 40),
                const SizedBox(height: TSizes.md),
                Text(
                  'No upcoming assignments',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: TSizes.sm),
                Text(
                  'All caught up!',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final assignments = snapshot.data!;

        return Container(
          padding: const EdgeInsets.all(TSizes.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: Column(
            children: [
              for (var i = 0; i < assignments.length; i++) ...[
                if (i > 0) const Divider(height: TSizes.spaceBtwnSections),
                _buildAssignmentItem(
                  context,
                  assignment: assignments[i],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAssignmentItem(BuildContext context, {required Assignment assignment}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(TSizes.sm),
        decoration: BoxDecoration(
          color: TColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(TSizes.sm),
        ),
        child: const Icon(
          Icons.assignment,
          color: TColors.primary,
          size: 24,
        ),
      ),
      title: Text(assignment.title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(assignment.courseId, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: TSizes.xs),
          Text('Due ${_formatDate(assignment.dueDate)}',
              style: Theme.of(context).textTheme.bodySmall?.apply(color: Colors.red)),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, size: 16),
        onPressed: () {
          // Navigate to assignment details
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}