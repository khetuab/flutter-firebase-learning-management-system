import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/instructor/dashboard/widgets/quick_actions.dart';
import 'package:learning_management_system/Features/instructor/dashboard/widgets/teacher_sidebar.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/stat_card.dart';
import '../../../../models/app_user.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Obx(() {
      final user = controller.appUser;

      return Theme(
        data: Theme.of(context).copyWith(
          primaryColor: TColors.primary,
          scaffoldBackgroundColor: TColors.light,
          appBarTheme: AppBarTheme(
            backgroundColor: TColors.primary,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
            centerTitle: false,
            titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.zero,
            color: Colors.white, // Add this for better compatibility
            shadowColor: Colors.black.withOpacity(0.1), // Add shadow color
            surfaceTintColor: Colors.transparent, // Important for Material 3
          ),
        ),
        child: Scaffold(
          drawer: isDesktop ? null : TeacherSidebar(user: user.value!),
          appBar: AppBar(
            title: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: TColors.light,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: user.value?.profilePicture != null && user.value!.profilePicture!.isNotEmpty
                        ? NetworkImage(user.value!.profilePicture!)
                        : const AssetImage('assets/images/content/default-image-icon.png') as ImageProvider,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Hello, ${user.value?.firstName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: Badge(
                    smallSize: 8,
                    child: const Icon(Icons.notifications_none, size: 26),
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          body: Row(
            children: [
              // Sidebar for desktop view
              if (isDesktop)
                SizedBox(
                  width: 280,
                  child: TeacherSidebar(user: user.value!),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with welcome message
                      _buildWelcomeHeader(context, controller.appUser),
                      const SizedBox(height: TSizes.spaceBtwnSections),

                      // Stat Cards
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWideScreen = constraints.maxWidth > 800;
                          return GridView.count(
                            shrinkWrap: true,
                            crossAxisCount: isWideScreen ? 4 : 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: isWideScreen ? 0.8 : 1.2, // More compact aspect ratio for wide screens
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              StatCard(
                                label: 'Courses Created',
                                icon: Icons.menu_book,
                                value: controller.totalCourses.toString(),
                                color: TColors.primary3,
                                compact: isWideScreen, // Add this prop to your StatCard
                              ),
                              StatCard(
                                label: 'Students Enrolled',
                                icon: Icons.people,
                                value: controller.totalStudents.toString(),
                                color: TColors.primary3,
                                compact: isWideScreen,
                              ),
                              StatCard(
                                label: 'Completion Rate',
                                icon: Icons.check_circle,
                                value: '${controller.avgCompletionRate}%',
                                color: TColors.primary3,
                                compact: isWideScreen,
                              ),
                              StatCard(
                                label: 'Pending Grades',
                                icon: Icons.assignment_late,
                                value: controller.pendingAssignments.toString(),
                                color: TColors.primary3,
                                compact: isWideScreen,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: TSizes.spaceBtwnSections),

                      // Quick Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Quick Actions',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: TColors.dark,
                            ),
                          ),
                          if (MediaQuery.of(context).size.width > 600)
                            Text(
                              'Manage your classroom',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: TColors.darkerGrey,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: TSizes.spaceBtwnItems),
                      _buildQuickActions(context, controller),
                      const SizedBox(height: TSizes.spaceBtwnSections),

                      // Recent Activities
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Activities',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: TColors.dark,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: TSizes.spaceBtwnItems),
                      _buildRecentActivities(context, controller),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildWelcomeHeader(BuildContext context, Rx<AppUser?> user) {
    final appUser = user.value; // Extract the actual AppUser value

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back, ${appUser?.firstName ?? 'Teacher'}!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: TColors.dark,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Here\'s what\'s happening with your courses today',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: TColors.darkerGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, DashboardController controller) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: isWide
          ? Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          QuickActionButton(
            icon: Icons.add,
            label: 'Add Course',
            onTap: controller.onAddCourse,
            isWide: isWide,
          ),
          QuickActionButton(
            icon: Icons.assignment_turned_in,
            label: 'Grade Submissions',
            onTap: controller.onGradeSubmissions,
            isWide: isWide,
          ),
          QuickActionButton(
            icon: Icons.announcement,
            label: 'Send Announcement',
            onTap: controller.onSendAnnouncement,
            isWide: isWide,
          ),
          QuickActionButton(
            icon: Icons.bar_chart,
            label: 'View Reports',
            onTap: controller.onViewReports,
            isWide: isWide,
          ),
        ],
      )
          : Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          QuickActionButton(
            icon: Icons.add,
            label: 'Add Course',
            onTap: controller.onAddCourse,
          ),
          QuickActionButton(
            icon: Icons.assignment_turned_in,
            label: 'Grade',
            onTap: controller.onGradeSubmissions,
          ),
          QuickActionButton(
            icon: Icons.announcement,
            label: 'Announce',
            onTap: controller.onSendAnnouncement,
          ),
          QuickActionButton(
            icon: Icons.bar_chart,
            label: 'Reports',
            onTap: controller.onViewReports,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities(BuildContext context, DashboardController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ...controller.recentActivities.map((activity) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: TColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.timeline, color: TColors.primary),
                  ),
                  title: Text(
                    activity.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    activity.timeAgo,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: TColors.darkerGrey,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: TColors.darkerGrey),
                ),
              );
            }).toList(),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {},
                child: const Text('See all activities'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}