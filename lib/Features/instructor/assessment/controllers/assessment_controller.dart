import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/utils/constants/colors.dart';

import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../models/app_user.dart';
import '../../../../models/assignment.dart';
import '../../../../models/quiz.dart';
import '../../../student/courses/models/quiz_submission.dart';
import '../models/assessment.dart';

class AssessmentController extends GetxController {
  static AssessmentController get instance => Get.find();

  final _firestore = FirebaseFirestore.instance;
  final Rx<AppUser?> appUser = Rx<AppUser?>(null);


  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      print('[AssessmentController] Loading user data...');
      final authRepo = Get.find<AuthenticationRepository>();
      final firebaseUser = authRepo.authUser;

      if (firebaseUser == null) {
        print('[AssessmentController] No authenticated Firebase user found');
        return;
      }

      print(
          '[AssessmentController] Fetching user document for UID: ${firebaseUser
              .uid}');
      final userDoc = await _firestore
          .collection('Users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        print(
            '[AssessmentController] User document does not exist in Firestore');
        return;
      }

      print('[AssessmentController] User document found: ${userDoc.data()}');
      appUser.value = AppUser.fromSnapshot(userDoc);
      print('[AssessmentController] User data loaded successfully');
    } catch (e, stackTrace) {
      print('[AssessmentController] Error loading user data: $e');
      print(stackTrace);
      rethrow;
    }
  }

  // Get all assignments for instructor's courses
  // Future<List<Assignment>> getAssignments(String instructorId) async {
  //   final courses = await _firestore
  //       .collection('Courses')
  //       .where('instructorId', isEqualTo: instructorId)
  //       .get();
  //
  //   final assignments = <Assignment>[];
  //
  //   for (final course in courses.docs) {
  //     final modules = await _firestore
  //         .collection('Courses/${course.id}/Modules')
  //         .get();
  //
  //     for (final module in modules.docs) {
  //       final assignmentSnap = await _firestore
  //           .collection('Courses/${course.id}/Modules/${module.id}/Assignments')
  //           .get();
  //
  //       assignments.addAll(assignmentSnap.docs.map((doc) =>
  //           Assignment.fromMap(doc.id, {
  //             ...doc.data(),
  //             'courseId': course.id,
  //             'moduleId': module.id,
  //           })
  //       ));
  //     }
  //   }
  //   return assignments;
  // }

  Future<List<dynamic>> getAssessments(String instructorId) async {
    try {
      final assignments = await _getAllAssignments(instructorId);
      final quizzes = await _getAllQuizzes(instructorId);
      return [...assignments, ...quizzes];
    } catch (e, stackTrace) {
      Get.snackbar('Error', 'Failed to load assessments',
          backgroundColor: TColors.error);
      return [];
    }
  }

  Future<Map<String, String>> getStudentNames(List<String> studentIds) async {
    final users = await _firestore
        .collection('Users')
        .where(FieldPath.documentId, whereIn: studentIds)
        .get();
    return {
      for (final doc in users.docs)
        doc.id: '${doc.get('firstName')} ${doc.get('lastName')}'
    };
  }

  Future<void> gradeSubmission({
    required String submissionId,
    required double score,
    required String feedback,
    required bool isQuiz,
  }) async {
    if (isQuiz) {
      await gradeSubmission(
        submissionId: submissionId,
        score: score,
        feedback: feedback,
        isQuiz: true,
      );
    } else {
      try {
        await _firestore.collection('assignmentSubmissions').doc(submissionId).update({
          'score': score,
          'feedback': feedback,
          'isGraded': true,
          'gradedAt': FieldValue.serverTimestamp(),
        });
        Get.snackbar(
          'Success',
          'Grade submitted',
          backgroundColor: TColors.primary,
          colorText: TColors.white,
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to submit grade: ${e.toString()}',
          backgroundColor: TColors.error,
        );
      }
    }
  }

  Future<List<Assignment>> _getAllAssignments(String instructorId) async {
    final assignments = <Assignment>[];
    final courses = await _firestore
        .collection('Courses')
        .where('instructorId', isEqualTo: instructorId)
        .get();

    for (final course in courses.docs) {
      final modules = await _firestore
          .collection('Courses/${course.id}/Modules')
          .get();

      for (final module in modules.docs) {
        final assignmentsSnap = await _firestore
            .collection('Courses/${course.id}/Modules/${module.id}/Assignments')
            .get();

        for (final doc in assignmentsSnap.docs) {
          // Get submission count for each assignment
          final submissions = await _firestore
              .collection('assignmentSubmissions')
              .where('assignmentId', isEqualTo: doc.id)
              .count()
              .get();

          assignments.add(Assignment.fromMap(doc.id, {
            ...doc.data(),
            'courseId': course.id,
            'moduleId': module.id,
            'submissionsCount': submissions.count,
          }));
        }
      }
    }
    return assignments;
  }

  Future<List<Quiz>> _getAllQuizzes(String instructorId) async {
    try {
      final courses = await _firestore
          .collection('Courses')
          .where('instructorId', isEqualTo: instructorId)
          .get();

      final allQuizzes = <Quiz>[];

      for (final course in courses.docs) {
        final modules = await _firestore
            .collection('Courses/${course.id}/Modules')
            .get();

        for (final module in modules.docs) {
          final quizzes = await _firestore
              .collection('Courses/${course.id}/Modules/${module.id}/Quizzes')
              .get();

          for (final doc in quizzes.docs) {
            final submissions = await _firestore
                .collection('quizSubmissions')
                .where('quizId', isEqualTo: doc.id)
                .count()
                .get();

            allQuizzes.add(Quiz.fromMap(
              doc.id,
              {
                ...doc.data(),
                'courseId': course.id,
                'moduleId': module.id,
                'submissionsCount': submissions.count,
                'questions': (doc.data()['questions'] as List<dynamic>?)
                    ?.map((q) => q is Map ? q : {})
                    .toList() ?? [],
              },
            ));
          }
        }
      }
      return allQuizzes;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load quizzes: ${e.toString()}',
        backgroundColor: TColors.error,
        colorText: TColors.white,
      );
      return [];
    }
  }

  // ========== MATCHES grading_screen.dart CALL ==========
  Future<List<Submission>> getSubmissions(String assessmentId, {bool isQuiz = false}) async {
    try {
      if (isQuiz) {
        final submissions = await getQuizSubmissions(assessmentId);
        return submissions.map((quizSub) => Submission(
          id: quizSub.id,
          assignmentId: '',
          quizId: quizSub.quizId,
          studentId: quizSub.studentId,
          answerText: quizSub.answers.values.join('\n'), // Simplified
          score: quizSub.score,
          feedback: '', // Will be updated during grading
          submittedAt: quizSub.submittedAt,
          isGraded: quizSub.isGraded,
        )).toList();
      } else {
        final snap = await _firestore
            .collection('assignmentSubmissions')
            .where('assignmentId', isEqualTo: assessmentId)
            .get();
        return snap.docs.map((doc) => Submission.fromMap(doc.id, doc.data())).toList();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load submissions: ${e.toString()}',
        backgroundColor: TColors.error,
      );
      return [];
    }
  }

  // Get all quiz submissions for a specific quiz
  Future<List<QuizSubmission>> getQuizSubmissions(String quizId) async {
    try {
      final snap = await _firestore
          .collection('quizSubmissions')
          .where('quizId', isEqualTo: quizId)
          .get();

      return snap.docs
          .map((doc) => QuizSubmission.fromFirestore(doc))
          .toList();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load quiz submissions: ${e.toString()}',
        backgroundColor: TColors.error,
      );
      return [];
    }
  }

  // Grade a submission (works for both assignments and quizzes)

}