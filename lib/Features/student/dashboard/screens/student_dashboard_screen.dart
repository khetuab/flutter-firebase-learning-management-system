import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';
import '../../../../common/widgets/shimmer.dart';
import '../../../../models/course.dart';
import '../../../../models/enrollment.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../controllers/student_dashboard_controller.dart';
import '../widgets/course_card.dart';
import '../widgets/student_sidebar.dart';
import '../widgets/upcoming_assignments.dart';
import 'notifications.dart';

class StudentDashboardScreen extends StatelessWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StudentDashboardController());
    final dark = THelperFunctions.isDarkMode(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      // Mobile drawer (only for smaller screens)
      drawer: !isDesktop ? const StudentSidebar() : null,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const TShimmerEffect(width: double.infinity, height: double.infinity);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sidebar for desktop
            if (isDesktop)
              SizedBox(
                width: 280,
                child: Container(
                  color: Colors.white,
                  child: const StudentSidebar(),
                ),
              ),

            // Main content
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // Sliver App Bar - Works for both mobile and desktop
                  SliverAppBar(
                    expandedHeight: isDesktop ? 180 : 120,
                    floating: false,
                    pinned: true,
                    automaticallyImplyLeading: !isDesktop,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              TColors.primary,
                              TColors.primary.withOpacity(0.9),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? TSizes.defaultSpace * 2 : TSizes.defaultSpace,
                              vertical: TSizes.defaultSpace,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Welcome back,',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: isDesktop ? 16 : 14,
                                            )),
                                        Text(controller.student.fullName,
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: isDesktop ? 24 : 20,
                                              fontWeight: FontWeight.bold,
                                            )),
                                      ],
                                    ),
                                    if (!isDesktop)
                                      IconButton(
                                        icon: const Icon(Icons.menu, color: Colors.white),
                                        onPressed: () => Scaffold.of(context).openDrawer(),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      IconButton(
                        icon: Badge(
                          label: Obx(() => Text(controller.unreadMessagesCount.value.toString())),
                          child: const Icon(Icons.notifications_outlined, color: Colors.white),
                        ),
                        onPressed: () => Get.to(()=>NotificationsScreen()),
                      ),
                      if (isDesktop)
                        Padding(
                          padding: const EdgeInsets.only(right: TSizes.defaultSpace),
                          child: _buildProfileAvatar(controller, 30),
                        ),
                    ],
                  ),

                  // Main Content
                  SliverPadding(
                    padding: EdgeInsets.all(isDesktop ? TSizes.defaultSpace * 1.5 : TSizes.defaultSpace),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Courses Section
                        _SectionHeading(
                          title: 'My Courses',
                          showActionButton: true,
                          buttonTitle: 'View All',
                          onPressed: () => Get.toNamed('/student-courses'),
                        ),
                        const SizedBox(height: TSizes.spaceBtwnItems),

                        if (controller.enrolledCourses.isEmpty)
                          _buildEmptyCoursesState()
                        else
                          _buildCoursesGrid(controller, isDesktop),

                        const SizedBox(height: TSizes.spaceBtwnSections * 1.5),

                        // Upcoming Assignments
                        _SectionHeading(
                          title: 'Upcoming Deadlines',
                          showActionButton: true,
                          buttonTitle: 'View All',
                          onPressed: () => Get.toNamed('/student-assignments'),
                        ),
                        const SizedBox(height: TSizes.spaceBtwnItems),
                        const UpcomingAssignments(),

                        // Recent Activity (only for desktop screens)
                        if (isDesktop) ...[
                          const SizedBox(height: TSizes.spaceBtwnSections * 1.5),
                          _SectionHeading(
                            title: 'Recent Activity',
                            showActionButton: true,
                            buttonTitle: 'See All',
                            onPressed: () => Get.toNamed('/student-activity'),
                          ),
                          const SizedBox(height: TSizes.spaceBtwnItems),
                          _buildRecentActivity(context),
                        ],

                        const SizedBox(height: TSizes.spaceBtwnSections * 2),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildProfileAvatar(StudentDashboardController controller, double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: controller.student.profilePicture != null &&
          controller.student.profilePicture!.isNotEmpty
          ? ClipOval(
        child: Image.network(
          controller.student.profilePicture!,
          fit: BoxFit.cover,
          width: radius * 2,
          height: radius * 2,
          errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(controller, radius),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
        ),
      )
          : _buildFallbackAvatar(controller, radius),
    );
  }

  Widget _buildFallbackAvatar(StudentDashboardController controller, double radius) {
    return Text(
      controller.student.fullName.isNotEmpty
          ? controller.student.fullName[0].toUpperCase()
          : 'U',
      style: GoogleFonts.poppins(
        color: TColors.primary,
        fontSize: radius * 0.8,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildEmptyCoursesState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TSizes.spaceBtwnSections),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.school_outlined, size: 60, color: Colors.grey.withOpacity(0.5)),
            const SizedBox(height: TSizes.md),
            Text('No courses enrolled yet',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey,
                )),
            const SizedBox(height: TSizes.sm),
            ElevatedButton(
              onPressed: () => Get.toNamed('/courses'),
              child: Text('Browse Courses'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoursesGrid(StudentDashboardController controller, bool isDesktop) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 3 : 2,
        mainAxisSpacing: TSizes.gridViewSpacing,
        crossAxisSpacing: TSizes.gridViewSpacing,
        mainAxisExtent: 240,
      ),
      itemCount: controller.pairedCourseData.length,
      itemBuilder: (_, index) {
        final courseData = controller.pairedCourseData[index];
        return CourseCard(
          course: courseData['course'] as Course,
          enrollment: courseData['enrollment'] as Enrollment,
        );
      },
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(TSizes.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(TSizes.cardRadiuslg),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          _buildActivityItem(
            context,
            icon: Icons.assignment_turned_in,
            title: 'Assignment Submitted',
            subtitle: 'Introduction to Flutter',
            time: '2 hours ago',
            color: Colors.green,
          ),
          const Divider(height: TSizes.spaceBtwnSections),
          _buildActivityItem(
            context,
            icon: Icons.quiz,
            title: 'Quiz Completed',
            subtitle: 'Dart Fundamentals',
            time: '1 day ago',
            color: Colors.blue,
          ),
          const Divider(height: TSizes.spaceBtwnSections),
          _buildActivityItem(
            context,
            icon: Icons.video_library,
            title: 'Video Watched',
            subtitle: 'Widgets Deep Dive',
            time: '2 days ago',
            color: Colors.purple,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required String time,
        required Color color,
      }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(TSizes.sm),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(TSizes.sm),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: TSizes.xs),
          Text(time, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, size: 16),
        onPressed: () {},
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.showActionButton = true,
    this.buttonTitle = 'View all',
    this.onPressed,
    this.textColor,
  });

  final String title;
  final bool showActionButton;
  final String buttonTitle;
  final VoidCallback? onPressed;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textColor ?? Theme.of(context).primaryColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (showActionButton)
          TextButton(
            onPressed: onPressed,
            child: Text(
              buttonTitle,
              style: GoogleFonts.poppins(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}