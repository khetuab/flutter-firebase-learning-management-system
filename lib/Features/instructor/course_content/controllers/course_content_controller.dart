import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/models/assignment.dart';
import 'package:learning_management_system/models/module.dart';
import 'package:learning_management_system/models/quiz.dart';
import 'package:learning_management_system/utils/constants/colors.dart';

import '../../../../models/lesson.dart';

class CourseContentController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RxList<Module> modules = <Module>[].obs;
  final Rx<dynamic> selectedContent = Rx<dynamic>(null);
  final RxString courseId = ''.obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;


  @override
  void onReady() {
    super.onReady();
    _log('Controller initialized');
    final args = Get.arguments;
    if (args != null && args['courseId'] != null) {
      _log('Loading content for course: ${args['courseId']}');
      loadContent(args['courseId']);
    } else {
      _logError('No courseId provided in arguments');
    }
  }

  void _log(String message) {
    debugPrint('[CourseContentController] $message');
  }

  void _logError(String message) {
    debugPrint('[CourseContentController] ERROR: $message');
  }

  Future<void> loadContent(String courseId) async {
    _log('Loading content for course: $courseId');
    this.courseId.value = courseId;
    await loadCourseContent();
  }

  Future<void> loadCourseContent() async {
    try {
      _log('Starting to load course content');
      isLoading(true);
      errorMessage('');

      final modulesSnapshot = await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .orderBy('order')
          .get();

      _log('Found ${modulesSnapshot.docs.length} modules');
      modules.assignAll(modulesSnapshot.docs.map((doc) {
        return Module.fromMap(doc.id, doc.data());
      }));

      // Load content for each module
      for (var module in modules) {
        await _loadModuleContent(module);
      }

      if (modules.isNotEmpty) {
        _log('Auto-selecting first module');
        selectContent(modules.first);
      } else {
        _log('No modules found for this course');
      }
    } catch (e, stackTrace) {
      _logError('Failed to load course content: $e\n$stackTrace');
      errorMessage('Failed to load course content: ${e.toString()}');
      Get.snackbar('Error', errorMessage.value,
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
      _log('Finished loading course content');
    }
  }

  Future<void> _loadModuleContent(Module module) async {
    try {
      _log('Loading content for module: ${module.id}');

      // Load lessons
      final lessonsSnapshot = await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(module.id)
          .collection('Lessons')
          .orderBy('order')
          .get();

      module.lessons.assignAll(lessonsSnapshot.docs.map((doc) {
        return Lesson.fromMap(doc.id, doc.data());
      }));
      _log('Loaded ${module.lessons.length} lessons');

      // Load quizzes
      final quizzesSnapshot = await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(module.id)
          .collection('Quizzes')
          .orderBy('order')
          .get();

      module.quizzes.assignAll(quizzesSnapshot.docs.map((doc) {
        final quiz = Quiz.fromMap(doc.id, doc.data());
        _log('Loaded quiz: ${quiz.title} with ${quiz.questions.length} questions');
        return quiz;
      }));
      _log('Loaded ${module.quizzes.length} quizzes');

      // Load assignments
      final assignmentsSnapshot = await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(module.id)
          .collection('Assignments')
          .orderBy('order')
          .get();

      module.assignments.assignAll(assignmentsSnapshot.docs.map((doc) {
        return Assignment.fromMap(doc.id, doc.data());
      }));
      _log('Loaded ${module.assignments.length} assignments');

    } catch (e, stackTrace) {
      _logError('Failed to load module content: $e\n$stackTrace');
      errorMessage('Failed to load module content: ${e.toString()}');
      Get.snackbar('Error', errorMessage.value,
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> addModule(String title) async {
    try {
      print('[addModule] Starting module creation...');
      print('[addModule] Current courseId: ${courseId.value}');
      print('[addModule] New module title: $title');

      isLoading(true);
      print('[addModule] Loading state set to true');
      if (courseId.value.isEmpty) {
        Get.snackbar('Error', 'No course selected',
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      // Create document reference
      final newModuleRef = _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc();

      print('[addModule] Created Firestore reference with ID: ${newModuleRef.id}');

      final newModule = Module(
        id: newModuleRef.id,
        courseId: courseId.value,
        title: title,
        order: modules.length,
      );

      print('[addModule] Created module object: ${newModule.toMap()}');

      // Firestore operation
      print('[addModule] Starting Firestore set operation...');
      await newModuleRef.set(newModule.toMap());
      print('[addModule] Firestore set operation completed successfully');

      // Update local state
      modules.add(newModule);
      modules.refresh();
      print('[addModule] Added module to local state. Total modules now: ${modules.length}');

      Get.snackbar('Success', 'Module added successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
      print('[addModule] Success snackbar shown');

    } catch (e, stackTrace) {
      print('[addModule] ERROR: ${e.toString()}');
      print('[addModule] Stack trace: $stackTrace');

      Get.snackbar('Error', 'Failed to add module: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
      print('[addModule] Error snackbar shown');

    } finally {
      isLoading(false);
      print('[addModule] Loading state set to false');
    }
  }

  Future<void> addLesson(String moduleId, String title) async {
    try {
      isLoading(true);
      final module = modules.firstWhere((m) => m.id == moduleId);
      final newLessonRef = _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(moduleId)
          .collection('Lessons')
          .doc();

      final newLesson = Lesson(
        id: newLessonRef.id,
        moduleId: moduleId,
        title: title,
        videoUrl: '',
        description: '',
        downloadables: [],
        order: module.lessons.length,
      );

      await newLessonRef.set(newLesson.toMap());
      module.lessons.add(newLesson);
      modules.refresh();
      Get.snackbar('Success', 'Lesson added successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to add lesson: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> addQuiz(
      String moduleId,
      String title,
      int timeLimit,
      int passingScore,
      int totalQuistions
      ) async {
    try {
      if (title.isEmpty) {
        throw 'Quiz title cannot be empty';
      }
      if (timeLimit <= 0) {
        throw 'Time limit must be greater than 0';
      }
      if (passingScore <= 0 || passingScore > 100) {
        throw 'Passing score must be between 1 and 100';
      }
      if (totalQuistions < 1 ){
        throw 'Total questions can not be less than 0';
      }

      isLoading(true);

      // Find the module
      final module = modules.firstWhere(
            (m) => m.id == moduleId,
        orElse: () => throw 'Module not found',
      );

      // Create new quiz document reference
      final newQuizRef = _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(moduleId)
          .collection('Quizzes')
          .doc();

      // Create new quiz with default empty questions
      final newQuiz = Quiz(
        id: newQuizRef.id,
        courseId: courseId.value,
        moduleId: moduleId, // Added moduleId to match model
        title: title,
        timeLimit: timeLimit,
        passingScore: passingScore,
        questions: [],
        totalQuestions: totalQuistions, // Initialize with empty questions list
      );

      // Firestore transaction for atomic operation
      await _firestore.runTransaction((transaction) async {
        // Set the new quiz document
        transaction.set(newQuizRef, newQuiz.toMap());

        // Update the module's quiz count if needed
        // (Add this if you track counts in the module document)
        final moduleRef = _firestore
            .collection('Courses')
            .doc(courseId.value)
            .collection('Modules')
            .doc(moduleId);

        transaction.update(moduleRef, {
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      // Update local state
      module.quizzes.add(newQuiz);
      modules.refresh();

      Get.snackbar(
        'Success',
        'Quiz "$title" added successfully',
        backgroundColor: TColors.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Select the newly created quiz
      selectContent(newQuiz);

    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add quiz: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      debugPrint('Error adding quiz: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> addAssignment(
      String moduleId,
      String title,
      String instructions,
      DateTime dueDate,
      int maxScore, {
        List<String> referenceFiles = const [],
      }) async {
    try {
      // Input validation
      if (title.isEmpty) {
        throw 'Assignment title cannot be empty';
      }
      if (instructions.isEmpty) {
        throw 'Instructions cannot be empty';
      }
      if (dueDate.isBefore(DateTime.now())) {
        throw 'Due date must be in the future';
      }
      if (maxScore <= 0) {
        throw 'Max score must be greater than 0';
      }

      isLoading(true);

      // Find the module
      final module = modules.firstWhere(
            (m) => m.id == moduleId,
        orElse: () => throw 'Module not found',
      );

      // Create new assignment document reference
      final newAssignmentRef = _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(moduleId)
          .collection('Assignments')
          .doc();

      // Create new assignment
      final newAssignment = Assignment(
        id: newAssignmentRef.id,
        courseId: courseId.value,
        moduleId: moduleId, // Added moduleId to match model
        title: title,
        instructions: instructions,
        dueDate: dueDate,
        maxScore: maxScore,
        referenceFiles: referenceFiles,
      );

      // Firestore transaction for atomic operation
      await _firestore.runTransaction((transaction) async {
        // Set the new assignment document
        transaction.set(newAssignmentRef, newAssignment.toMap());

        // Update the module's assignment count if needed
        final moduleRef = _firestore
            .collection('Courses')
            .doc(courseId.value)
            .collection('Modules')
            .doc(moduleId);

        transaction.update(moduleRef, {
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      // Update local state
      module.assignments.add(newAssignment);
      modules.refresh();

      Get.snackbar(
        'Success',
        'Assignment "$title" added successfully',
        backgroundColor: TColors.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Select the newly created assignment
      selectContent(newAssignment);

    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add assignment: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      debugPrint('Error adding assignment: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateModule(Module module) async {
    try {
      isLoading(true);
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(module.id)
          .update(module.toMap());

      final index = modules.indexWhere((m) => m.id == module.id);
      if (index != -1) {
        modules[index] = module;
        modules.refresh();
      }
      Get.snackbar('Success', 'Module updated successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update module: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateLesson(Lesson lesson) async {
    try {
      isLoading(true);
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(lesson.moduleId)
          .collection('Lessons')
          .doc(lesson.id)
          .update(lesson.toMap());

      final module = modules.firstWhere((m) => m.id == lesson.moduleId);
      final index = module.lessons.indexWhere((l) => l.id == lesson.id);
      if (index != -1) {
        module.lessons[index] = lesson;
        modules.refresh();
      }
      Get.snackbar('Success', 'Lesson updated successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update lesson: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateQuiz(Quiz quiz) async {
    try {
      // Validate inputs
      if (quiz.title.isEmpty) {
        throw 'Quiz title cannot be empty';
      }
      if (quiz.timeLimit <= 0) {
        throw 'Time limit must be greater than 0';
      }
      if (quiz.passingScore <= 0 || quiz.passingScore > 100) {
        throw 'Passing score must be between 1 and 100';
      }
      if (quiz.questions.isEmpty) {
        throw 'Quiz must have at least one question';
      }

      isLoading(true);

      // Update in Firestore
      await _firestore
          .collection('Courses')
          .doc(quiz.courseId)
          .collection('Modules')
          .doc(quiz.moduleId)
          .collection('Quizzes')
          .doc(quiz.id)
          .update(quiz.toMap());

      // Update local state
      final module = modules.firstWhere(
            (m) => m.id == quiz.moduleId,
        orElse: () => throw 'Module not found',
      );

      final index = module.quizzes.indexWhere((q) => q.id == quiz.id);
      if (index != -1) {
        module.quizzes[index] = quiz;
        modules.refresh();
      }

      Get.snackbar(
        'Success',
        'Quiz "${quiz.title}" updated successfully',
        backgroundColor: TColors.primary,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update quiz: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      debugPrint('Error updating quiz: $e');
      rethrow; // Re-throw to allow handling in the UI if needed
    } finally {
      isLoading(false);
    }
  }
  Future<void> updateAssignment(Assignment assignment) async {
    try {
      isLoading(true);
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(assignment.moduleId)
          .collection('Assignments')
          .doc(assignment.id)
          .update(assignment.toMap());

      final module = modules.firstWhere((m) => m.id == assignment.moduleId);
      final index = module.assignments.indexWhere((a) => a.id == assignment.id);
      if (index != -1) {
        module.assignments[index] = assignment;
        modules.refresh();
      }
      Get.snackbar('Success', 'Assignment updated successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update assignment: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteModule(String moduleId) async {
    try {
      isLoading(true);
      // Delete all subcollections first
      await _deleteCollection('courses/${courseId.value}/modules/$moduleId/lessons');
      await _deleteCollection('courses/${courseId.value}/modules/$moduleId/quizzes');
      await _deleteCollection('courses/${courseId.value}/modules/$moduleId/assignments');

      // Then delete the module
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .collection('Modules')
          .doc(moduleId)
          .delete();

      modules.removeWhere((m) => m.id == moduleId);
      Get.snackbar('Success', 'Module deleted successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete module: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> _deleteCollection(String collectionPath) async {
    final snapshot = await _firestore.collection(collectionPath).get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> saveDraft() async {
    try {
      isLoading(true);
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .update({'status': 'draft'});

      Get.snackbar('Success', 'Course saved as draft',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save draft: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<void> publishCourse() async {
    try {
      isLoading(true);
      await _firestore
          .collection('Courses')
          .doc(courseId.value)
          .update({'status': 'published', 'publishedAt': FieldValue.serverTimestamp()});

      Get.snackbar('Success', 'Course published successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'Failed to publish course: ${e.toString()}',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  void selectContent(dynamic content) {
    selectedContent.value = content;
  }
}