// lib/student/forum/controller/forum_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../models/forum_reply.dart';
import '../models/forum_thread.dart';
import '../models/forum_vote.dart';

class ForumController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late String userId;
  late String userRole; // 'student' or 'instructor'
  late String userName;
  bool _isInitialized = false;
  List<String> _instructorCourseIds = [];

  @override
  void onInit() {
    super.onInit();
    _initializeUserData();
  }

  // In ForumController's _initializeUserData method
  Future<void> _initializeUserData() async {
    try {
      userId = AuthenticationRepository.instance.authUser!.uid;

      final userDoc = await _firestore.collection('Users').doc(userId).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        userName = userData['userName'] ?? 'Anonymous';
        userRole = (userData['role'] as String? ?? 'STUDENT').toUpperCase();

        // For instructors, fetch their course IDs
        if (userRole == 'INSTRUCTOR') {
          final coursesSnapshot = await _firestore.collection('courses')
              .where('instructorId', isEqualTo: userId)
              .get();
          _instructorCourseIds = coursesSnapshot.docs.map((doc) => doc.id).toList();
        }
      } else {
        userName = 'Anonymous';
        userRole = 'STUDENT';
      }

      _isInitialized = true;
      update();
    } catch (e) {
      if (kDebugMode) print('Error initializing user data: $e');
      userId = 'unknown';
      userName = 'Anonymous';
      userRole = 'STUDENT';
      _instructorCourseIds = [];
      _isInitialized = true;
      update();
    }
  }

  // Threads
  Future<List<ForumThread>> getThreadsForCourse(String courseId, {bool questionsOnly = false}) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      Query query = _firestore.collection('forum_threads')
          .where('courseId', isEqualTo: courseId)
          .orderBy('isPinned', descending: true)
          .orderBy('createdAt', descending: true);

      if (questionsOnly) {
        query = query.where('isQuestion', isEqualTo: true);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => ForumThread.fromDocument(doc)).toList();
    } catch (e) {
      if (kDebugMode) print('Error getting threads: $e');
      throw Exception('Failed to load threads');
    }
  }

  Future<ForumThread> getThread(String threadId) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      final doc = await _firestore.collection('forum_threads').doc(threadId).get();
      if (!doc.exists) throw Exception('Thread not found');
      return ForumThread.fromDocument(doc);
    } catch (e) {
      if (kDebugMode) print('Error getting thread: $e');
      throw Exception('Failed to load thread');
    }
  }

  Future<String> createThread({
    required String courseId,
    required String title,
    required String content,
    bool isQuestion = true,
    List<String> attachments = const [],
  }) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      if (userRole == 'STUDENT') {
        // Check if student is enrolled
        final enrollment = await _firestore.collection('Enrollments')
            .where('userId', isEqualTo: userId)
            .where('courseId', isEqualTo: courseId)
            .limit(1)
            .get();

        if (enrollment.docs.isEmpty) {
          throw Exception('Not enrolled in this course');
        }
      } else if (userRole == 'INSTRUCTOR') {
        // Check if instructor teaches this course
        if (!_instructorCourseIds.contains(courseId)) {
          throw Exception('Not teaching this course');
        }
      }

      final thread = ForumThread(
        id: '',
        courseId: courseId,
        authorId: userId,
        authorName: userName,
        title: title,
        content: content,
        createdAt: DateTime.now(),
        attachmentUrls: attachments,
        isQuestion: isQuestion,
        isPinned: userRole == 'INSTRUCTOR', // Auto-pin instructor posts
      );

      final docRef = await _firestore.collection('forum_threads').add(thread.toMap());
      return docRef.id;
    } catch (e) {
      if (kDebugMode) print('Error creating thread: $e');
      throw Exception('Failed to create thread: ${e.toString()}');
    }
  }

  // Replies
  Future<List<ForumReply>> getRepliesForThread(String threadId) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      final snapshot = await _firestore.collection('forum_replies')
          .where('threadId', isEqualTo: threadId)
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs.map((doc) => ForumReply.fromDocument(doc)).toList();
    } catch (e) {
      if (kDebugMode) print('Error getting replies: $e');
      throw Exception('Failed to load replies');
    }
  }

  Future<String> createReply({
    required String threadId,
    required String content,
    String? parentReplyId,
  }) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      final reply = ForumReply(
        id: '',
        threadId: threadId,
        authorId: userId,
        authorName: userName,
        content: content,
        createdAt: DateTime.now(),
        isInstructorReply: userRole == 'instructor',
        parentReplyId: parentReplyId,
      );

      // Add reply
      final docRef = await _firestore.collection('forum_replies').add(reply.toMap());

      // Update thread reply count
      await _firestore.collection('forum_threads').doc(threadId).update({
        'replyCount': FieldValue.increment(1),
      });

      return docRef.id;
    } catch (e) {
      if (kDebugMode) print('Error creating reply: $e');
      throw Exception('Failed to create reply');
    }
  }

  Future<void> togglePinThread(String threadId, bool shouldPin) async {
    if (userRole != 'INSTRUCTOR') throw Exception('Only instructors can pin threads');

    await _firestore.collection('forum_threads').doc(threadId).update({
      'isPinned': shouldPin,
    });
  }

  Future<void> deleteThread(String threadId) async {
    await _firestore.runTransaction((transaction) async {
      final threadDoc = await transaction.get(
          _firestore.collection('forum_threads').doc(threadId)
      );

      if (!threadDoc.exists) throw Exception('Thread not found');

      // Only author or instructor can delete
      final thread = ForumThread.fromDocument(threadDoc);
      if (thread.authorId != userId && userRole != 'INSTRUCTOR') {
        throw Exception('Not authorized');
      }

      // Delete thread and all replies
      transaction.delete(threadDoc.reference);

      final replies = await _firestore.collection('forum_replies')
          .where('threadId', isEqualTo: threadId)
          .get();

      for (final reply in replies.docs) {
        transaction.delete(reply.reference);
      }
    });
  }
  // Voting
  Future<void> voteThread(String threadId, int voteValue) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      final voteId = '${userId}_thread_$threadId';
      final voteRef = _firestore.collection('forum_votes').doc(voteId);

      await _firestore.runTransaction((transaction) async {
        final voteDoc = await transaction.get(voteRef);
        final threadRef = _firestore.collection('forum_threads').doc(threadId);

        if (voteDoc.exists) {
          final existingVote = ForumVote.fromMap(voteId, voteDoc.data()!);
          // If same vote, remove it
          if (existingVote.value == voteValue) {
            transaction.delete(voteRef);
            transaction.update(threadRef, {
              'voteCount': FieldValue.increment(-voteValue),
            });
          }
          // If different vote, update it
          else {
            transaction.update(voteRef, {'value': voteValue});
            transaction.update(threadRef, {
              'voteCount': FieldValue.increment(voteValue * 2),
            });
          }
        } else {
          // New vote
          transaction.set(voteRef, {
            'userId': userId,
            'targetId': threadId,
            'targetType': 'thread',
            'value': voteValue,
          });
          transaction.update(threadRef, {
            'voteCount': FieldValue.increment(voteValue),
          });
        }
      });
    } catch (e) {
      if (kDebugMode) print('Error voting on thread: $e');
      throw Exception('Failed to vote');
    }
  }

  Future<void> voteReply(String replyId, int voteValue) async {
    if (!_isInitialized) await _initializeUserData();

    try {
      final voteId = '${userId}_reply_$replyId';
      final voteRef = _firestore.collection('forum_votes').doc(voteId);
      final replyRef = _firestore.collection('forum_replies').doc(replyId);

      await _firestore.runTransaction((transaction) async {
        final voteDoc = await transaction.get(voteRef);

        if (voteDoc.exists) {
          final existingVote = ForumVote.fromMap(voteId, voteDoc.data()!);
          // If same vote, remove it
          if (existingVote.value == voteValue) {
            transaction.delete(voteRef);
            transaction.update(replyRef, {
              'voteCount': FieldValue.increment(-voteValue),
            });
          }
          // If different vote, update it
          else {
            transaction.update(voteRef, {'value': voteValue});
            transaction.update(replyRef, {
              'voteCount': FieldValue.increment(voteValue * 2),
            });
          }
        } else {
          // New vote
          transaction.set(voteRef, {
            'userId': userId,
            'targetId': replyId,
            'targetType': 'reply',
            'value': voteValue,
          });
          transaction.update(replyRef, {
            'voteCount': FieldValue.increment(voteValue),
          });
        }
      });
    } catch (e) {
      if (kDebugMode) print('Error voting on reply: $e');
      throw Exception('Failed to vote');
    }
  }

  // Mark as solution
  Future<void> markAsSolution(String threadId, String replyId) async {
    if (!_isInitialized) await _initializeUserData();

    if (userRole != 'instructor') throw Exception('Only instructors can mark solutions');

    try {
      await _firestore.runTransaction((transaction) async {
        // Get thread to verify ownership
        final threadDoc = await transaction.get(
            _firestore.collection('forum_threads').doc(threadId)
        );

        if (!threadDoc.exists) throw Exception('Thread not found');
        final thread = ForumThread.fromDocument(threadDoc);

        // Only thread author or course instructor can mark solution
        if (thread.authorId != userId && userRole != 'instructor') {
          throw Exception('Not authorized');
        }

        // Update reply
        transaction.update(
          _firestore.collection('forum_replies').doc(replyId),
          {'isSolution': true},
        );

        // Close thread if it's a question
        if (thread.isQuestion) {
          transaction.update(
            _firestore.collection('forum_threads').doc(threadId),
            {'isClosed': true},
          );
        }
      });
    } catch (e) {
      if (kDebugMode) print('Error marking solution: $e');
      throw Exception('Failed to mark solution');
    }
  }
}