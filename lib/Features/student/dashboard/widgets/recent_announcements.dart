import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../instructor/announcement/models/announcement_model.dart';
import '../controllers/student_dashboard_controller.dart';

class RecentAnnouncements extends StatelessWidget {
  const RecentAnnouncements({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StudentDashboardController.instance;

    return Obx(() {
      if (controller.announcements.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(TSizes.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: Column(
            children: [
              Icon(Icons.announcement_outlined, color: Colors.grey, size: 40),
              const SizedBox(height: TSizes.md),
              Text(
                'No recent announcements',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(TSizes.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            for (var i = 0; i < controller.announcements.length; i++) ...[
              if (i > 0) const Divider(height: TSizes.spaceBtwnSections),
              _buildAnnouncementItem(context, announcement: controller.announcements[i]),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildAnnouncementItem(BuildContext context, {required Announcement announcement}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(TSizes.sm),
        decoration: BoxDecoration(
          color: TColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(TSizes.sm),
        ),
        child: const Icon(
          Icons.announcement,
          color: TColors.primary,
          size: 24,
        ),
      ),
      title: Text(announcement.title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(announcement.courseId, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: TSizes.xs),
          Text('Posted ${_formatDate(announcement.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: TSizes.sm),
          Text(
            announcement.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, size: 16),
        onPressed: () {
          // Navigate to announcement details
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}