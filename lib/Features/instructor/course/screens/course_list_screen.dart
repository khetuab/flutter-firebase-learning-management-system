import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/course.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../course_content/controllers/course_content_controller.dart';
import '../../course_content/course_content_screen.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';
import '../controllers/course_controller.dart';
import 'course_form_screen.dart';

class CourseListScreen extends StatelessWidget {
  CourseListScreen({super.key});
  final controller = Get.find<CourseController>();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Obx(() {
      if (controller.appUser.value == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.isLoading.value && controller.courses.isEmpty) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Colors.white,
          floatingActionButton: isDesktop ? null : FloatingActionButton(
            onPressed: () => Get.to(() => CourseFormScreen()),
            backgroundColor: TColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          drawer: isDesktop ? null : TeacherSidebar(user: controller.appUser.value!),
          appBar: isDesktop
              ? null
              : AppBar(
            foregroundColor: TColors.primary,
            backgroundColor: TColors.white,
            title: Text(
              'Manage Courses',
              style: GoogleFonts.poppins(
                color: TColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            bottom: TabBar(
              indicatorColor: TColors.primary,
              labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              tabs: [
                Tab(text: 'Published'),
                Tab(text: 'Drafts'),
              ],
            ),
          ),
          body: Row(
            children: [
              // Sidebar for desktop
              if (isDesktop)
                SizedBox(
                  width: 280,
                  child: TeacherSidebar(user: controller.appUser.value!),
                ),

              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // Title & TabBar (for desktop only)
                    if (isDesktop)
                      Container(
                        color: TColors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        child: Row(
                          children: [
                            Text(
                              'Manage Courses',
                              style: GoogleFonts.poppins(
                                color: TColors.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add, size: 16),
                              label: Text(
                                'New Course',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                              ),
                              onPressed: () => Get.to(() => CourseFormScreen()),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: TColors.primary,
                                foregroundColor: TColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (isDesktop)
                      Container(
                        color: Colors.white,
                        child: TabBar(
                          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                          labelColor: TColors.primary,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: TColors.primary,
                          tabs: [
                            Tab(text: 'Published'),
                            Tab(text: 'Drafts'),
                          ],
                        ),
                      ),

                    // Loading indicator
                    if (controller.isLoading.value)
                      const LinearProgressIndicator(),

                    // Course List
                    const SizedBox(height: 12),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildCourseList(controller.publishedCourses, isDesktop),
                          _buildCourseList(controller.draftCourses, isDesktop),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCourseList(List<Course> courses, bool isDesktop) {
    if (controller.isLoading.value && courses.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = _calculateCardWidth(constraints.maxWidth);
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Wrap(
                spacing: TSizes.defaultSpace,
                runSpacing: TSizes.defaultSpace,
                alignment: WrapAlignment.start,
                children: List.generate(4, (index) => SizedBox(
                  width: cardWidth,
                  child: const CircularProgressIndicator(),
                )),
              ),
            ),
          );
        },
      );
    }

    if (courses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No courses found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first course by clicking the + button',
              style: GoogleFonts.poppins(),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _calculateCardWidth(constraints.maxWidth);
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: TSizes.defaultSpace,
              runSpacing: TSizes.defaultSpace,
              alignment: WrapAlignment.start,
              children: courses.map((course) => SizedBox(
                width: cardWidth,
                child: CourseCard(
                  course: course,
                  onEdit: () => Get.to(() => CourseFormScreen(course: course)),
                  onDelete: () => _confirmDelete(course),
                  onDuplicate: () => controller.duplicateCourse(course),
                ),
              )).toList(),
            ),
          ),
        );
      },
    );
  }

  double _calculateCardWidth(double screenWidth) {
    if (screenWidth > 1200) return 300;
    if (screenWidth > 900) return 250;
    if (screenWidth > 300) return 150;
    return screenWidth - (2 * TSizes.defaultSpace);
  }

  void _confirmDelete(Course course) {
    Get.defaultDialog(
      title: 'Delete Course',
      titleStyle: GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
        color: TColors.primary,
      ),
      middleText: 'Are you sure you want to delete "${course.title}"?',
      middleTextStyle: GoogleFonts.poppins(),
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: TColors.primary,
      cancelTextColor: TColors.primary,
      buttonColor: Colors.transparent,
      onConfirm: () {
        controller.deleteCourse(course.id);
        Get.back();
      },
    );
  }

}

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = TColors.primary;

    return Card(
      color: TColors.white,
      elevation: 0.5,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TSizes.cardRadiussm),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(TSizes.cardRadiussm),
        onTap: onEdit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail Image
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(TSizes.cardRadiussm),
                ),
                child: AspectRatio(
                  aspectRatio: 16/12,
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
                        size: TSizes.iconxs,
                        color: isDark ? TColors.grey : TColors.darkGrey,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.sm+4,
                  vertical: TSizes.sm
              ),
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
                        borderRadius: BorderRadius.circular(TSizes.borderradiussm),
                      ),
                      child: Text(
                        course.status.toUpperCase(),
                        style: GoogleFonts.poppins(
                            color: TColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: MediaQuery.of(context).size.width > 600
                                ? MediaQuery.of(context).size.width > 1000 ? 8 : 6
                                : 4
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
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              fontSize: MediaQuery.of(context).size.width > 600
                                  ? MediaQuery.of(context).size.width > 1000 ? 16 : 14
                                  : 12
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: TSizes.sm),
                      Text(
                        '\$${course.price.toStringAsFixed(2)}',
                        style: GoogleFonts.poppins(
                            color: TColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: MediaQuery.of(context).size.width > 600
                                ? MediaQuery.of(context).size.width > 1000 ? 16 : 14
                                : 12
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.sm),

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
                          style: GoogleFonts.poppins(
                            fontSize: 10,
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
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isDark ? TColors.grey : TColors.darkGrey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: TSizes.sm),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        context,
                        icon: Icons.edit_calendar_outlined,
                        label: 'Content',
                        onPressed: () {
                          if (Get.isRegistered<CourseContentController>()) {
                            Get.delete<CourseContentController>();
                          }
                          Get.put(CourseContentController());
                          Get.to(
                                () => CourseContentScreen(),
                            arguments: {'courseId': course.id},
                            preventDuplicates: false,
                          );
                        },
                        color: TColors.primary,
                      ),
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
                        color: TColors.primary,
                      ),
                      _buildActionButton(
                        context,
                        icon: Icons.delete,
                        label: 'Delete',
                        onPressed: onDelete,
                        color: TColors.primary,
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
          iconSize: MediaQuery.of(context).size.width < 700
              ? TSizes.iconsm-2
              : TSizes.iconsm,
        ),
        if (MediaQuery.of(context).size.width > 1190 &&
            MediaQuery.of(context).size.width < 1023)
          Text(
            label,
            style: GoogleFonts.poppins(
              color: color,
              fontSize: MediaQuery.of(context).size.width < 700 ? 8 : 10,
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(String status, bool isDark) {
    switch (status.toUpperCase()) {
      case 'PUBLISHED':
        return TColors.primary;
      case 'DRAFT':
        return TColors.primary3;
      case 'ARCHIVED':
        return isDark ? TColors.darkerGrey : TColors.grey;
      default:
        return TColors.primary;
    }
  }
}