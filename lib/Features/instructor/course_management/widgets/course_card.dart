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
  final VoidCallback? onManageContent;

  const CourseCard({
    super.key,
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
    this.onManageContent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? TColors.white : TColors.dark;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(TSizes.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
        onTap: onEdit,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: isSmallScreen ? 180 : 220,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with image and status
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(TSizes.cardRadiuslg),
                        ),
                        color: isDark ? TColors.darkerGrey : TColors.light,
                        image: course.thumbnailUrl.isNotEmpty
                            ? DecorationImage(
                          image: NetworkImage(course.thumbnailUrl),
                          fit: BoxFit.cover,
                        )
                            : null,
                      ),
                      child: course.thumbnailUrl.isEmpty
                          ? Center(
                        child: Icon(
                          Icons.menu_book,
                          size: TSizes.iconlg,
                          color: isDark ? TColors.grey : TColors.darkGrey,
                        ),
                      )
                          : null,
                    ),
                    Positioned(
                      top: TSizes.sm,
                      right: TSizes.sm,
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
                  ],
                ),
              ),

              // Course content
              Flexible(
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? TSizes.sm : TSizes.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title and price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              course.title,
                              style: theme.textTheme.titleMedium?.copyWith(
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
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: TColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: TSizes.xs),

                      // Date range
                      _buildInfoRow(
                        context,
                        icon: Icons.calendar_today,
                        text: '${DateFormat('MMM d').format(course.startDate)} - '
                            '${DateFormat('MMM d, y').format(course.endDate)}',
                        isDark: isDark,
                      ),

                      const SizedBox(height: TSizes.xs),

                      // Enrollment count
                      _buildInfoRow(
                        context,
                        icon: Icons.people,
                        text: '${course.totalEnrolled} enrolled',
                        isDark: isDark,
                      ),

                      const Spacer(),

                      // Action buttons
                      _buildActionButtons(context, isSmallScreen),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, {
        required IconData icon,
        required String text,
        required bool isDark,
      }) {
    return Row(
      children: [
        Icon(
          icon,
          size: TSizes.iconxs,
          color: isDark ? TColors.grey : TColors.darkGrey,
        ),
        const SizedBox(width: TSizes.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isDark ? TColors.grey : TColors.darkGrey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isSmallScreen) {
    final actions = [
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
      if (onManageContent != null)
        _buildActionButton(
          context,
          icon: Icons.library_books,
          label: 'Content',
          onPressed: onManageContent!,
          color: TColors.primary3,
        ),
    ];

    return isSmallScreen
        ? Wrap(
      spacing: 8,
      runSpacing: 4,
      alignment: WrapAlignment.spaceEvenly,
      children: actions,
    )
        : SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: actions,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(icon, color: color),
            onPressed: onPressed,
            tooltip: label,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            iconSize: TSizes.iconmd,
          ),
          const SizedBox(height: TSizes.xs),
          if (MediaQuery.of(context).size.width > 1190 && MediaQuery.of(context).size.width < 1023)Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontSize: 10,
            ),
          ),
        ],
      ),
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