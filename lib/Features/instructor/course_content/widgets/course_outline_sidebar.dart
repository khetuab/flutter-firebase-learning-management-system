import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/course_content_controller.dart';


class CourseOutlineSidebar extends StatelessWidget {
  final Function(dynamic)? onItemSelected;

  const CourseOutlineSidebar({super.key, this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseContentController>();

    return Obx(() => ListView.builder(
      itemCount: controller.modules.length,
      itemBuilder: (context, moduleIndex) {
        final module = controller.modules[moduleIndex];
        return ExpansionTile(
          title: Text(module.title),
          initiallyExpanded: moduleIndex == 0,
          children: [
            // Lessons
            if (module.lessons.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(left: 16.0, top: 8),
                child: Text('Lessons', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ...module.lessons.map((lesson) => ListTile(
                title: Text(lesson.title),
                leading: const Icon(Icons.video_library),
                onTap: () => onItemSelected?.call(lesson),
              )),
            ],

            // Quizzes
            if (module.quizzes.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(left: 16.0, top: 8),
                child: Text('Quizzes', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ...module.quizzes.map((quiz) => ListTile(
                title: Text(quiz.title),
                leading: const Icon(Icons.quiz),
                trailing: Text('${quiz.questions.length} questions'),
                onTap: () => onItemSelected?.call(quiz),
              )),
            ],

            // Assignments
            if (module.assignments.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(left: 16.0, top: 8),
                child: Text('Assignments', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ...module.assignments.map((assignment) => ListTile(
                title: Text(assignment.title),
                leading: const Icon(Icons.assignment),
                onTap: () => onItemSelected?.call(assignment),
              )),
            ],
          ],
          onExpansionChanged: (expanded) {
            if (expanded) {
              onItemSelected?.call(module);
            }
          },
        );
      },
    ));
  }
}