import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:learning_management_system/Features/instructor/course_content/widgets/assignment_editor_controller.dart';
import 'package:learning_management_system/Features/instructor/course_content/widgets/module_editor.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../models/assignment.dart';
import '../../../models/lesson.dart';
import '../../../models/module.dart';
import '../../../models/quiz.dart';
import 'controllers/course_content_controller.dart';
import 'widgets/course_outline_sidebar.dart';
import 'widgets/lesson_editor.dart';
import 'widgets/quiz_editor.dart';

class CourseContentScreen extends StatelessWidget {
  final CourseContentController controller = Get.find<CourseContentController>();

  CourseContentScreen({super.key});


  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Content Editor'),
        actions: [
          if (!isMobile) ...[
            TextButton(
              onPressed: controller.saveDraft,
              child: const Text('Save Draft', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: controller.publishCourse,
              child: const Text('Publish'),
            ),
            const SizedBox(width: 16),
          ],
        ],
      ),
      drawer: isMobile ? _buildMobileDrawer() : null,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.modules.isEmpty) {
          return _buildEmptyState();
        }

        return isMobile ? _buildMobileLayout() : _buildDesktopLayout();
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddContentDialog,
        backgroundColor: TColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No content yet',
            style: Get.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text('Add your first module using the + button'),
        ],
      ),
    );
  }

  Widget _buildEditorContent() {
    return Container(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Obx(() {
        if (controller.selectedContent.value == null && controller.modules.isNotEmpty) {
          return ModuleEditor(module: controller.modules.first);
        }

        final selected = controller.selectedContent.value;
        if (selected is Module) {
          return ModuleEditor(module: selected);
        } else if (selected is Lesson) {
          return LessonEditor(lesson: selected);
        } else if (selected is Quiz) {
          return QuizEditor(quiz: selected);
        } else if (selected is Assignment) {
          return AssignmentEditor(assignment: selected);
        }
        return _buildEmptyState();
      }),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar
        SizedBox(
          width: 300,
          child: CourseOutlineSidebar(
            onItemSelected: (content) {
              controller.selectContent(content);
              if (Get.context != null && MediaQuery.of(Get.context!).size.width < 768) {
                Navigator.of(Get.context!).pop(); // Close drawer on mobile
              }
            },
          ),
        ),
        // Main content
        Expanded(
          child: _buildEditorContent(),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return _buildEditorContent();
  }


  Widget _buildMobileDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: TColors.primary),
            child: const Text('Course Outline',
                style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          const CourseOutlineSidebar(),
        ],
      ),
    );
  }

  void _showAddContentDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add New Content'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.folder, color: TColors.primary),
              title: const Text('New Module'),
              onTap: () {
                Get.back();
                _showAddModuleDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library, color: TColors.primary),
              title: const Text('New Lesson'),
              onTap: () {
                Get.back();
                _showAddLessonDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz, color: TColors.primary),
              title: const Text('New Quiz'),
              onTap: () {
                Get.back();
                _showAddQuizDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment, color: TColors.primary),
              title: const Text('New Assignment'),
              onTap: () {
                Get.back();
                _showAddAssignmentDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddModuleDialog() {
    final TextEditingController titleController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Module'),
        content: TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'Module Title',
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: TColors.primary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                controller.addModule(titleController.text);
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text('Add Module'),
          ),
        ],
      ),
    );
  }

  void _showAddLessonDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController moduleIdController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Lesson',style: TextStyle(color: TColors.white),),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.modules.isEmpty)
              const Text('No modules available. Create a module first.',
                  style: TextStyle(color: Colors.red)),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Module',
                border: const OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: TColors.primary),
                ),
              ),
              items: controller.modules.map((module) {
                return DropdownMenuItem(
                  value: module.id,
                  child: Text(module.title),
                );
              }).toList(),
              onChanged: (value) => moduleIdController.text = value ?? '',
            ),
            const SizedBox(height: TSizes.spaceBtwnInputFields),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Lesson Title',
                border: const OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: TColors.primary),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty &&
                  moduleIdController.text.isNotEmpty) {
                controller.addLesson(
                  moduleIdController.text,
                  titleController.text,
                );
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text('Add Lesson'),
          ),
        ],
      ),
    );
  }

  void _showAddQuizDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController totalQuestionsController = TextEditingController();
    final TextEditingController moduleIdController = TextEditingController();
    final TextEditingController timeLimitController = TextEditingController(text: '30');
    final TextEditingController passingScoreController = TextEditingController(text: '70');

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Quiz'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.modules.isEmpty)
                const Text('No modules available. Create a module first.',
                    style: TextStyle(color: Colors.red)),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Module',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
                items: controller.modules.map((module) {
                  return DropdownMenuItem(
                    value: module.id,
                    child: Text(module.title),
                  );
                }).toList(),
                onChanged: (value) => moduleIdController.text = value ?? '',
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Quiz Title',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),const SizedBox(height: TSizes.spaceBtwnInputFields),
              TextField(
                controller: totalQuestionsController,
                decoration: InputDecoration(
                  labelText: 'Toal Questions',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: timeLimitController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Time Limit (min)',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: TColors.primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: TSizes.spaceBtwnInputFields),
                  Expanded(
                    child: TextField(
                      controller: passingScoreController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Passing Score (%)',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: TColors.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty &&
                  moduleIdController.text.isNotEmpty) {
                controller.addQuiz(
                  moduleIdController.text,
                  titleController.text,
                  int.tryParse(timeLimitController.text) ?? 30,
                  int.tryParse(passingScoreController.text) ?? 70,
                  int.tryParse(totalQuestionsController.text) ??2,
                );
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text('Add Quiz'),
          ),
        ],
      ),
    );
  }

  void _showAddAssignmentDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController moduleIdController = TextEditingController();
    final TextEditingController instructionsController = TextEditingController();
    final TextEditingController maxScoreController = TextEditingController(text: '100');
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));

    Get.dialog(
      AlertDialog(
        title: const Text('Add New Assignment'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.modules.isEmpty)
                const Text('No modules available. Create a module first.',
                    style: TextStyle(color: Colors.red)),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Module',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
                items: controller.modules.map((module) {
                  return DropdownMenuItem(
                    value: module.id,
                    child: Text(module.title),
                  );
                }).toList(),
                onChanged: (value) => moduleIdController.text = value ?? '',
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Assignment Title',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              TextField(
                controller: instructionsController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Instructions',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: Get.context!,
                    initialDate: dueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: TColors.primary,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.black,
                          ),
                          dialogBackgroundColor: Colors.white,
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null && picked != dueDate) {
                    dueDate = picked;
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due Date',
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: TColors.primary),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat.yMMMd().format(dueDate)),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),
              TextField(
                controller: maxScoreController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Max Score',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty &&
                  moduleIdController.text.isNotEmpty &&
                  instructionsController.text.isNotEmpty) {
                controller.addAssignment(
                  moduleIdController.text,
                  titleController.text,
                  instructionsController.text,
                  dueDate,
                  int.tryParse(maxScoreController.text) ?? 100,
                );
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text('Add Assignment'),
          ),
        ],
      ),
    );
  }
// Similar methods for _showAddLessonDialog, _showAddQuizDialog, _showAddAssignmentDialog
}