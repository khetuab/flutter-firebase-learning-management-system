import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';

import '../../../../models/messages.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../controllers/student_dashboard_controller.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);
    final controller = Get.find<StudentDashboardController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            )),
        centerTitle: true,
        backgroundColor: TColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_as_unread_outlined, color: Colors.white),
            onPressed: controller.markAllMessagesAsRead,
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return _buildNotificationList(controller, dark);
      }),
    );
  }

  Widget _buildNotificationList(StudentDashboardController controller, bool dark) {
    if (controller.messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined,
                size: 60, color: dark ? Colors.white54 : Colors.grey),
            const SizedBox(height: TSizes.md),
            Text('No notifications yet',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: dark ? Colors.white70 : Colors.grey,
                )),
          ],
        ),
      );
    }

    return AnimatedList(
      key: controller.notificationListKey,
      initialItemCount: controller.messages.length,
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      itemBuilder: (context, index, animation) {
        final message = controller.messages[index];
        return _buildNotificationItem(message, animation, controller);
      },
    );
  }

  Widget _buildNotificationItem(
      Message message, Animation<double> animation, StudentDashboardController controller) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: TSizes.spaceBtwnItems),
          child: Dismissible(
            key: Key(message.id),
            direction: DismissDirection.endToStart,
            background: Container(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              return await Get.defaultDialog(
                title: 'Delete Notification?',
                middleText: 'Are you sure you want to delete this notification?',
                textConfirm: 'Delete',
                textCancel: 'Cancel',
                confirmTextColor: Colors.white,
                onConfirm: () => Get.back(result: true),
                onCancel: () => Get.back(result: false),
              );
            },
            onDismissed: (direction) => controller.deleteMessage(message.id),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
              ),
              color: !message.isRead
                  ? TColors.primary.withOpacity(0.1)
                  : Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
                onTap: () {
                  if (!message.isRead) {
                    controller.markMessageAsRead(message.id);
                  }
                  // You could add navigation to message details here
                },
                child: Padding(
                  padding: const EdgeInsets.all(TSizes.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Notification Icon with unread indicator
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(TSizes.sm),
                            decoration: BoxDecoration(
                              color: TColors.primary.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _getNotificationIcon(message.content),
                              color: TColors.primary,
                              size: 24,
                            ),
                          ),
                          if (!message.isRead)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: TSizes.spaceBtwnItems),

                      // Notification content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getNotificationTitle(message.content),
                              style: GoogleFonts.poppins(
                                fontWeight: !message.isRead
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: !message.isRead
                                    ? TColors.primary
                                    : null,
                              ),
                            ),
                            const SizedBox(height: TSizes.xs),
                            Text(
                              message.content,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: TSizes.xs),
                            Text(
                              _formatTime(message.timestamp),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String content) {
    if (content.toLowerCase().contains('assignment')) {
      return Icons.assignment_outlined;
    } else if (content.toLowerCase().contains('grade')) {
      return Icons.grade_outlined;
    } else if (content.toLowerCase().contains('announcement')) {
      return Icons.announcement_outlined;
    } else if (content.toLowerCase().contains('message')) {
      return Icons.message_outlined;
    }
    return Icons.notifications_outlined;
  }

  String _getNotificationTitle(String content) {
    if (content.toLowerCase().contains('assignment')) {
      return 'New Assignment';
    } else if (content.toLowerCase().contains('grade')) {
      return 'Grade Update';
    } else if (content.toLowerCase().contains('announcement')) {
      return 'Course Announcement';
    } else if (content.toLowerCase().contains('message')) {
      return 'New Message';
    }
    return 'Notification';
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 30) {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    }
    return 'Just now';
  }
}