import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/assignment.dart';
import '../../../../models/lesson.dart';
import '../../../../models/module.dart';
import '../../../../models/quiz.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_content_controller.dart';

class CourseStructureSidebar extends StatelessWidget {
  final bool dark;
  final bool isDesktop;
  final List<Module> modules;
  final dynamic selectedContent;
  final Function(dynamic) onSelectContent;
  final double courseProgress;

  const CourseStructureSidebar({
    super.key,
    required this.dark,
    required this.isDesktop,
    required this.modules,
    required this.selectedContent,
    required this.onSelectContent,
    required this.courseProgress,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseContentControllerS>();

    return Container(
      width: isDesktop ? 320 : 260,
      decoration: BoxDecoration(
        color: dark ? TColors.dark : Colors.white,
        border: Border(
          right: BorderSide(
            color: dark ? TColors.darkerGrey : TColors.grey,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Course Header in Sidebar
          _buildCourseHeader(controller),

          // Search Bar (optional)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TSizes.defaultSpace,
              vertical: TSizes.sm,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search content...',
                prefixIcon: Icon(Icons.search, color: dark ? TColors.lightGrey : TColors.darkGrey),
                filled: true,
                fillColor: dark ? TColors.darkGrey : TColors.light,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(TSizes.md),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (query) {
                // Implement search functionality if needed
              },
            ),
          ),

          // Expandable Module List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(top: TSizes.sm),
              itemCount: modules.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: dark ? TColors.darkerGrey : TColors.grey,
              ),
              itemBuilder: (context, moduleIndex) {
                final module = modules[moduleIndex];
                return _buildModuleItem(module, controller);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseHeader(CourseContentControllerS controller) {
    final progressPercentage = (courseProgress * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      decoration: BoxDecoration(
        color: dark ? TColors.darkGrey : TColors.light,
        border: Border(
          bottom: BorderSide(
            color: dark ? TColors.darkerGrey : TColors.grey,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  selectedContent is Module
                      ? (selectedContent as Module).title
                      : 'Course Content',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: dark ? TColors.white : TColors.dark,
                  ),
                ),
              ),
              Obx(() => Icon(
                Icons.notifications,
                color: controller.hasNewContent.value
                    ? TColors.primary
                    : (dark ? TColors.lightGrey : TColors.darkGrey),
              )),
            ],
          ),
          const SizedBox(height: TSizes.sm),
          LinearProgressIndicator(
            value: courseProgress,
            backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
            color: TColors.primary,
            minHeight: 6,
          ),
          const SizedBox(height: TSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$progressPercentage% Complete',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: dark ? TColors.lightGrey : TColors.darkGrey,
                ),
              ),
              Obx(() => Text(
                '${controller.completedItems.value}/${controller.totalItems.value}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: dark ? TColors.lightGrey : TColors.darkGrey,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModuleItem(Module module, CourseContentControllerS controller) {
    final progress = _calculateModuleProgress(module, controller);
    final isExpanded = module == selectedContent ||
        (selectedContent != null &&
            (selectedContent is Lesson ||
                selectedContent is Quiz ||
                selectedContent is Assignment) &&
            (selectedContent as dynamic).moduleId == module.id);

    return Theme(
      data: Theme.of(Get.context!).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        initiallyExpanded: isExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: TSizes.defaultSpace),
        childrenPadding: const EdgeInsets.only(left: TSizes.md),
        leading: SizedBox(
          width: 24,
          height: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 2,
                color: TColors.primary,
                backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
              ),
              Text(
                '${(progress * 100).toInt()}',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: dark ? TColors.white : TColors.dark,
                ),
              ),
            ],
          ),
        ),
        title: Text(
          module.title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        children: [
          ...module.lessons.map((lesson) => _buildLessonItem(lesson, controller)),
          ...module.quizzes.map((quiz) => _buildQuizItem(quiz, controller)),
          ...module.assignments.map((assignment) => _buildAssignmentItem(assignment, controller)),
        ],
      ),
    );
  }

  Widget _buildLessonItem(Lesson lesson, CourseContentControllerS controller) {
    final isSelected = selectedContent is Lesson && (selectedContent as Lesson).id == lesson.id;
    final isCompleted = (controller.lessonProgress[lesson.id] ?? 0) >= 0.99;

    return Obx(() {
      final isBookmarked = controller.bookmarkedLessons.contains(lesson.id);

      return ListTile(
        contentPadding: const EdgeInsets.only(left: TSizes.xl),
        leading: Icon(
          isCompleted ? Icons.check_circle :
          isSelected ? Icons.play_circle_filled : Icons.play_circle_outline,
          color: isCompleted ? Colors.green :
          isSelected ? TColors.primary : (dark ? TColors.lightGrey : TColors.darkGrey),
          size: 24,
        ),
        title: Text(
          lesson.title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isSelected || isCompleted
                ? TColors.primary
                : (dark ? TColors.lightGrey : TColors.darkGrey),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: isBookmarked
            ? const Icon(Icons.bookmark, size: 16, color: TColors.primary)
            : null,
        onTap: () => onSelectContent(lesson),
      );
    });
  }

  Widget _buildQuizItem(Quiz quiz, CourseContentControllerS controller) {
    final isSelected = selectedContent is Quiz && (selectedContent as Quiz).id == quiz.id;
    final isCompleted = (controller.quizProgress[quiz.id] ?? 0) >= 0.99;

    return ListTile(
      contentPadding: const EdgeInsets.only(left: TSizes.xl),
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.quiz_outlined,
        color: isCompleted ? Colors.green :
        isSelected ? TColors.primary : (dark ? TColors.lightGrey : TColors.darkGrey),
        size: 24,
      ),
      title: Text(
        quiz.title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: isSelected || isCompleted
              ? TColors.primary
              : (dark ? TColors.lightGrey : TColors.darkGrey),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          decoration: isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      onTap: () => onSelectContent(quiz),
    );
  }

  Widget _buildAssignmentItem(Assignment assignment, CourseContentControllerS controller) {
    final isSelected = selectedContent is Assignment && (selectedContent as Assignment).id == assignment.id;
    final isCompleted = (controller.assignmentProgress[assignment.id] ?? 0) >= 0.99;
    final isDueSoon = assignment.dueSoon;

    return ListTile(
      contentPadding: const EdgeInsets.only(left: TSizes.xl),
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.assignment_outlined,
        color: isCompleted ? Colors.green :
        isSelected ? TColors.primary : (dark ? TColors.lightGrey : TColors.darkGrey),
        size: 24,
      ),
      title: Text(
        assignment.title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: isSelected || isCompleted
              ? TColors.primary
              : (dark ? TColors.lightGrey : TColors.darkGrey),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          decoration: isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: isDueSoon && !isCompleted
          ? Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.orange.shade100,
          borderRadius: BorderRadius.circular(TSizes.sm),
        ),
        child: Text(
          'Due soon',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.orange.shade800,
          ),
        ),
      )
          : null,
      onTap: () => onSelectContent(assignment),
    );
  }

  double _calculateModuleProgress(Module module, CourseContentControllerS controller) {
    double totalWeight = 0;
    double completedWeight = 0;

    for (var lesson in module.lessons) {
      totalWeight += lesson.weight;
      completedWeight += (controller.lessonProgress[lesson.id] ?? 0) * lesson.weight;
    }

    for (var quiz in module.quizzes) {
      totalWeight += quiz.weight;
      completedWeight += (controller.quizProgress[quiz.id] ?? 0) * quiz.weight;
    }

    for (var assignment in module.assignments) {
      totalWeight += assignment.weight;
      completedWeight += (controller.assignmentProgress[assignment.id] ?? 0) * assignment.weight;
    }

    return totalWeight > 0 ? (completedWeight / totalWeight).clamp(0.0, 1.0) : 0.0;
  }
}