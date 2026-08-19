import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/utils/constants/colors.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';
import '../../../../models/assignment.dart';
import '../../../../models/lesson.dart';
import '../../../../models/module.dart';
import '../../../../models/quiz.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../controllers/course_content_controller.dart';
import '../widgets/assignment_content_view.dart';
import '../widgets/course_structure_sidebar.dart';
import '../widgets/course_overview_header.dart';
import '../widgets/lesson_content_view.dart';
import '../widgets/module_content_view.dart';
import '../widgets/quiz_content_view.dart';

class CourseViewerScreen extends StatelessWidget {
  const CourseViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final controller = Get.put(CourseContentControllerS());

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sidebar - Course Structure (wrapped in Obx)
            Obx(() => CourseStructureSidebar(
              dark: dark,
              isDesktop: isDesktop,
              modules: controller.modules,
              selectedContent: controller.selectedContent.value,
              onSelectContent: controller.selectContent,
              courseProgress: controller.courseProgress.value,
            )),

            // Main Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(
                    isDesktop ? TSizes.defaultSpace * 1.5 : TSizes.defaultSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CourseOverviewHeader (wrapped in Obx)
                    Obx(() => CourseOverviewHeader(
                      courseTitle: controller.courseTitle.value,
                      instructorName: controller.instructorName.value,
                      courseDescription: controller.courseDescription.value,
                      progress: controller.courseProgress.value,
                      dark: dark,
                    )),
                    const SizedBox(height: TSizes.spaceBtwnSections),
                    // Dynamic content (wrapped in Obx)
                    Obx(() => _buildDynamicContent(
                      controller.selectedContent.value,
                      dark,
                    )),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildDynamicContent(dynamic selected, bool dark) {
    if (selected == null) {
      return Center(
        child: Text(
          'Select a module, lesson, quiz or assignment',
          style: GoogleFonts.poppins(),
        ),
      );
    }

    if (selected is Module) {
      return ModuleContentView(module: selected, dark: dark);
    } else if (selected is Lesson) {
      return LessonContentView(lesson: selected, dark: dark);
    } else if (selected is Quiz) {
      return QuizContentView(quiz: selected, dark: dark);
    } else if (selected is Assignment) {
      return AssignmentContentView(assignment: selected, dark: dark);
    }
    return const Center(child: Text('Unsupported content type'));
  }
}