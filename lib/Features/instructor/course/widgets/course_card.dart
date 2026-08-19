import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/course.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const CourseCard({
    super.key,
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? TColors.white : TColors.dark;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
        onTap: onEdit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(TSizes.cardRadiuslg),
              ),
              child: AspectRatio(
                aspectRatio: 16/9,
                child: course.thumbnailUrl.isNotEmpty
                    ? Image.network(
                  course.thumbnailUrl,
                  fit: BoxFit.cover,
                )
                    : Container(
                  color: isDark ? TColors.darkerGrey : TColors.light,
                  child: Center(
                    child: Icon(
                      Icons.menu_book,
                      size: TSizes.iconlg,
                      color: isDark ? TColors.grey : TColors.darkGrey,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(TSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status badge
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TSizes.sm,
                        vertical: TSizes.xs,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(course.status, isDark),
                        borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
                      ),
                      child: Text(
                        course.status.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: TColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: TSizes.sm),

                  // Title and Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          course.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: TSizes.sm),
                      Text(
                        '\$${course.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: TColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.md),

                  // Date and Enrollment
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: TSizes.iconxs,
                        color: isDark ? TColors.grey : TColors.darkGrey,
                      ),
                      const SizedBox(width: TSizes.xs),
                      Expanded(
                        child: Text(
                          '${DateFormat('MMM d').format(course.startDate)} - '
                              '${DateFormat('MMM d, y').format(course.endDate)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? TColors.grey : TColors.darkGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: TSizes.sm),
                      Icon(
                        Icons.people,
                        size: TSizes.iconxs,
                        color: isDark ? TColors.grey : TColors.darkGrey,
                      ),
                      const SizedBox(width: TSizes.xs),
                      Text(
                        '${course.totalEnrolled}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? TColors.grey : TColors.darkGrey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.md),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        context,
                        icon: Icons.edit,
                        label: 'Edit',
                        onPressed: onEdit,
                        color: TColors.primary,
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.copy,
                        label: 'Duplicate',
                        onPressed: onDuplicate,
                        color: TColors.success,
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.delete,
                        label: 'Delete',
                        onPressed: onDelete,
                        color: TColors.error,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback onPressed,
        required Color color,
      }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, color: color),
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          iconSize: TSizes.iconmd,
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status, bool isDark) {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return TColors.success;
      case 'DRAFT':
        return TColors.warning;
      case 'ARCHIVED':
        return isDark ? TColors.darkerGrey : TColors.grey;
      default:
        return TColors.primary;
    }
  }
}