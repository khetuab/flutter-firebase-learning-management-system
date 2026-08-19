import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';

import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../models/assignment.dart';
import '../../../../models/course.dart';
import '../../../../models/lesson.dart';
import '../../../../models/module.dart';
import '../../../../models/quiz.dart';

class CourseContentControllerS extends GetxController {
  final Logger _logger = Logger();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final RxList<Module> modules = <Module>[].obs;
  final Rx<dynamic> selectedContent = Rx<dynamic>(null);
  final RxString courseId = ''.obs;
  final isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxString courseTitle = ''.obs;
  final RxString instructorName = ''.obs;
  final RxString courseDescription = ''.obs;
  final RxDouble courseProgress = 0.0.obs;
  final Rx<Course?> currentCourse = Rx<Course?>(null);
  final currentUserId = AuthenticationRepository.instance.authUser!.uid;
  final RxMap<String, double> lessonProgress = <String, double>{}.obs;
  final RxMap<String, double> quizProgress = <String, double>{}.obs;
  final RxMap<String, double> assignmentProgress = <String, double>{}.obs;
  final RxInt completedItems = 0.obs;
  final RxInt totalItems = 0.obs;
  final RxBool hasNewContent = false.obs;
  final RxSet<String> bookmarkedLessons = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _logger.d('Initializing CourseContentControllerS');
    loadInitialData();
    //_loadUserProgress();
    _loadBookmarks();
  }

  Future<void> _loadUserProgress() async {
    try {
      // Add null/empty check for courseId
      if (courseId.isEmpty) {
        _logger.w('Cannot load progress - courseId is empty');
        return;
      }

      final progressDoc = await _firestore
          .collection('UserProgress')
          .doc(currentUserId)
          .collection('CourseProgress')
          .doc(courseId.value)
          .get();

      if (progressDoc.exists) {
        final data = progressDoc.data()!;
        lessonProgress.assignAll(
          Map<String, double>.from(data['lessonProgress'] ?? {}),
        );
        quizProgress.assignAll(
          Map<String, double>.from(data['quizProgress'] ?? {}),
        );
        assignmentProgress.assignAll(
          Map<String, double>.from(data['assignmentProgress'] ?? {}),
        );

        _calculateCourseProgress();
        _calculateCompletedItems();
      }
    } catch (e) {
      _logger.e('Error loading user progress', error: e);
    }
  }

  Future<void> _loadBookmarks() async {
    try {
      final userId = AuthenticationRepository.instance.authUser!.uid;
      final doc = await _firestore
          .collection('userBookmarks')
          .doc(userId)
          .get();

      if (doc.exists) {
        bookmarkedLessons.assignAll(
          (doc.data()?['bookmarkedLessons'] as List<dynamic>?)?.cast<String>() ?? [],
        );
      }
    } catch (e) {
      _logger.e('Error loading bookmarks', error: e);
    }
  }

  void _calculateCourseProgress() {
    double totalWeight = 0;
    double completedWeight = 0;

    for (var module in modules) {
      for (var lesson in module.lessons) {
        totalWeight += lesson.weight;
        completedWeight += (lessonProgress[lesson.id] ?? 0) * lesson.weight;
      }
      for (var quiz in module.quizzes) {
        totalWeight += quiz.weight;
        completedWeight += (quizProgress[quiz.id] ?? 0) * quiz.weight;
      }
      for (var assignment in module.assignments) {
        totalWeight += assignment.weight;
        completedWeight += (assignmentProgress[assignment.id] ?? 0) * assignment.weight;
      }
    }

    if (totalWeight > 0) {
      courseProgress.value = completedWeight / totalWeight;
    } else {
      courseProgress.value = 0.0;
    }
  }

  void _calculateCompletedItems() {
    int completed = 0;
    int total = 0;

    for (var module in modules) {
      for (var lesson in module.lessons) {
        total++;
        if ((lessonProgress[lesson.id] ?? 0) >= 0.99) completed++;
      }
      for (var quiz in module.quizzes) {
        total++;
        if ((quizProgress[quiz.id] ?? 0) >= 0.99) completed++;
      }
      for (var assignment in module.assignments) {
        total++;
        if ((assignmentProgress[assignment.id] ?? 0) >= 0.99) completed++;
      }
    }

    completedItems.value = completed;
    totalItems.value = total;
  }

  Future<void> updateLessonProgress(String lessonId, double progress) async {
    try {
      progress = progress.clamp(0.0, 1.0);
      lessonProgress[lessonId] = progress;

      await _firestore
          .collection('UserProgress')
          .doc(currentUserId)
          .collection('CourseProgress')
          .doc(courseId.value)
          .set({
        'lessonProgress': {lessonId: progress},
      }, SetOptions(merge: true));

      _calculateCourseProgress();
      _calculateCompletedItems();
      _updateOverallProgressInFirestore();
    } catch (e) {
      _logger.e('Error updating lesson progress', error: e);
    }
  }

  Future<void> updateQuizProgress(String quizId, double progress) async {
    try {
      progress = progress.clamp(0.0, 1.0);
      quizProgress[quizId] = progress;

      await _firestore
          .collection('UserProgress')
          .doc(currentUserId)
          .collection('CourseProgress')
          .doc(courseId.value)
          .set({
        'quizProgress': {quizId: progress},
      }, SetOptions(merge: true));

      _calculateCourseProgress();
      _calculateCompletedItems();
      _updateOverallProgressInFirestore();
    } catch (e) {
      _logger.e('Error updating quiz progress', error: e);
    }
  }

  Future<void> updateAssignmentProgress(String assignmentId, double progress) async {
    try {
      progress = progress.clamp(0.0, 1.0);
      assignmentProgress[assignmentId] = progress;

      await _firestore
          .collection('UserProgress')
          .doc(currentUserId)
          .collection('CourseProgress')
          .doc(courseId.value)
          .set({
        'assignmentProgress': {assignmentId: progress},
      }, SetOptions(merge: true));

      _calculateCourseProgress();
      _calculateCompletedItems();
      _updateOverallProgressInFirestore();
    } catch (e) {
      _logger.e('Error updating assignment progress', error: e);
    }
  }

  Future<void> _updateOverallProgressInFirestore() async {
    try {
      await _firestore
          .collection('UserCourseProgress')
          .doc('${currentUserId}_${courseId.value}')
          .set({
        'progress': courseProgress.value,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      _logger.e('Error updating overall progress', error: e);
    }
  }

  Future<void> toggleBookmark(String lessonId) async {
    try {
      final userId = AuthenticationRepository.instance.authUser!.uid;

      if (bookmarkedLessons.contains(lessonId)) {
        bookmarkedLessons.remove(lessonId);
        await _firestore
            .collection('userBookmarks')
            .doc(userId)
            .update({
          'bookmarkedLessons': FieldValue.arrayRemove([lessonId]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        bookmarkedLessons.add(lessonId);
        await _firestore
            .collection('userBookmarks')
            .doc(userId)
            .set({
          'bookmarkedLessons': FieldValue.arrayUnion([lessonId]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      _logger.e('Error updating bookmark', error: e);
      rethrow;
    }
  }

  Future<void> markLessonComplete(String lessonId) async {
    await updateLessonProgress(lessonId, 1.0);
  }

  Future<void> markQuizComplete(String quizId) async {
    await updateQuizProgress(quizId, 1.0);
  }

  Future<void> markAssignmentComplete(String assignmentId) async {
    await updateAssignmentProgress(assignmentId, 1.0);
  }

  bool hasNextLesson(String currentLessonId) {
    try {
      for (var module in modules) {
        final lessonIndex = module.lessons.indexWhere((l) => l.id == currentLessonId);
        if (lessonIndex != -1) {
          if (lessonIndex < module.lessons.length - 1) return true;

          final moduleIndex = modules.indexWhere((m) => m.id == module.id);
          for (var i = moduleIndex + 1; i < modules.length; i++) {
            if (modules[i].lessons.isNotEmpty) return true;
          }
        }
      }
      return false;
    } catch (e) {
      _logger.e('Error checking next lesson', error: e);
      return false;
    }
  }

  void navigateToNextLesson(String currentLessonId) {
    try {
      for (var module in modules) {
        final lessonIndex = module.lessons.indexWhere((l) => l.id == currentLessonId);
        if (lessonIndex != -1) {
          if (lessonIndex < module.lessons.length - 1) {
            selectContent(module.lessons[lessonIndex + 1]);
            return;
          }

          final moduleIndex = modules.indexWhere((m) => m.id == module.id);
          for (var i = moduleIndex + 1; i < modules.length; i++) {
            if (modules[i].lessons.isNotEmpty) {
              selectContent(modules[i].lessons.first);
              return;
            }
          }
        }
      }
    } catch (e) {
      _logger.e('Error navigating to next lesson', error: e);
    }
  }

  Future<void> loadInitialData() async {
    try {
      isLoading(true);
      final args = Get.arguments;

      if (args != null && args['courseId'] != null) {
        await loadContent(args['courseId']);
      }
    } catch (e, stackTrace) {
      _logger.e('Error in loadInitialData', error: e, stackTrace: stackTrace);
      errorMessage.value = 'Failed to load content';
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadContent(String courseId) async {
    try {
      isLoading(true);
      this.courseId.value = courseId;
      await _loadUserProgress();
      // Load course data
      final courseDoc = await _firestore.collection('Courses').doc(courseId).get();
      if (courseDoc.exists) {
        final data = courseDoc.data()!;
        courseTitle.value = data['title'] as String? ?? 'Untitled Course';
        instructorName.value = data['instructor'] as String? ?? 'Unknown Instructor';
        courseDescription.value = data['description'] as String? ?? 'No description';
        currentCourse.value = Course.fromMap(courseDoc.id, data);
      }

      // Load modules
      final modulesSnapshot = await _firestore
          .collection('Courses')
          .doc(courseId)
          .collection('Modules')
          .orderBy('order')
          .get();

      modules.assignAll(modulesSnapshot.docs.map((doc) => Module.fromMap(doc.id, doc.data())));

      // Load module content
      for (var module in modules) {
        await _loadModuleContent(module);
      }

      // Load initial progress
      await _loadUserProgress();

      // Select first module if available
      if (modules.isNotEmpty) {
        selectContent(modules.first);
      }
    } catch (e, stackTrace) {
      _logger.e('Error loading course content', error: e, stackTrace: stackTrace);
      errorMessage.value = 'Failed to load content';
    } finally {
      isLoading(false);
    }
  }

  Future<void> _loadModuleContent(Module module) async {
    try {
      // Load lessons
      final lessonsSnapshot = await _firestore
          .collection('Courses')
          .doc(module.courseId)
          .collection('Modules')
          .doc(module.id)
          .collection('Lessons')
          .orderBy('order')
          .get();
      module.lessons.assignAll(lessonsSnapshot.docs.map((doc) => Lesson.fromMap(doc.id, doc.data())));

      // Load quizzes
      final quizzesSnapshot = await _firestore
          .collection('Courses')
          .doc(module.courseId)
          .collection('Modules')
          .doc(module.id)
          .collection('Quizzes')
          .get();
      module.quizzes.assignAll(quizzesSnapshot.docs.map((doc) => Quiz.fromMap(doc.id, doc.data())));

      final assignmentsSnapshot = await _firestore
          .collection('Courses')
          .doc(module.courseId)
          .collection('Modules')
          .doc(module.id)
          .collection('Assignments')
          .get();
      module.assignments.assignAll(assignmentsSnapshot.docs.map((doc) => Assignment.fromMap(doc.id, doc.data())));
    } catch (e, stackTrace) {
      _logger.e('Error loading module content', error: e, stackTrace: stackTrace);
    }
  }

  void selectContent(dynamic content) {
    selectedContent.value = content;
  }
}