// lib/student/forum/screens/forum_home_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../models/course.dart';
import '../controllers/forum_controller.dart';
import '../models/forum_thread.dart';
import '../widgets/thread_card.dart';
import '../widgets/new_thread_dialog.dart';

class ForumHomeScreen extends StatefulWidget {
  const ForumHomeScreen({super.key});

  @override
  State<ForumHomeScreen> createState() => _ForumHomeScreenState();
}

class _ForumHomeScreenState extends State<ForumHomeScreen> {
  final ForumController _controller = Get.put(ForumController());
  Course? _selectedCourse;
  bool _showQuestionsOnly = true;
  String _searchQuery = '';
  late Future<List<DropdownMenuItem<Course>>> _coursesFuture;

  @override
  void initState() {
    super.initState();
    _coursesFuture = _buildCourseDropdownItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discussion Forum'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
          IconButton(
            icon: Icon(_showQuestionsOnly ? Icons.question_answer : Icons.forum),
            onPressed: () => setState(() => _showQuestionsOnly = !_showQuestionsOnly),
            tooltip: _showQuestionsOnly ? 'Show all discussions' : 'Show questions only',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: FutureBuilder<List<DropdownMenuItem<Course>>>(
              future: _coursesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return DropdownButtonFormField<Course>(
                    value: null,
                    hint: const Text('Loading courses...'),
                    items: const [],
                    onChanged: null,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                  return DropdownButtonFormField<Course>(
                    value: null,
                    hint: const Text('No courses available'),
                    items: const [],
                    onChanged: null,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  );
                }

                return DropdownButtonFormField<Course>(
                  value: _selectedCourse,
                  hint: const Text('Select a course'),
                  items: snapshot.data!,
                  onChanged: (course) => setState(() => _selectedCourse = course),
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                );
              },
            )
          ),
          Expanded(
            child: _selectedCourse == null
                ? const Center(child: Text('Please select a course'))
                : _buildThreadsList(),
          ),
        ],
      ),
      floatingActionButton: _selectedCourse != null
          ? FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showNewThreadDialog(context),
      )
          : null,
    );
  }

  Future<List<DropdownMenuItem<Course>>> _buildCourseDropdownItems() async {
    try {
      final userId = AuthenticationRepository.instance.authUser!.uid;
      final userRole = await _getUserRole(userId); // Implement this helper

      List<String> courseIds = [];

      if (userRole == 'INSTRUCTOR') {
        // Get courses where user is instructor
        final coursesSnapshot = await FirebaseFirestore.instance
            .collection('courses')
            .where('instructorId', isEqualTo: userId)
            .get();
        courseIds = coursesSnapshot.docs.map((doc) => doc.id).toList();
      } else {
        // Get enrolled courses for students
        final enrollmentSnapshot = await FirebaseFirestore.instance
            .collection('Enrollments')
            .where('userId', isEqualTo: userId)
            .get();
        courseIds = enrollmentSnapshot.docs
            .map((doc) => doc['courseId'] as String)
            .toList();
      }

      if (courseIds.isEmpty) return [];

      // Fetch all relevant courses
      final coursesSnapshot = await FirebaseFirestore.instance
          .collection('courses')
          .where(FieldPath.documentId, whereIn: courseIds)
          .get();

      return coursesSnapshot.docs.map((doc) {
        final course = Course.fromMap(doc.id, doc.data());
        return DropdownMenuItem<Course>(
          value: course,
          child: Text(course.title),
        );
      }).toList();
    } catch (e) {
      if (kDebugMode) print('Error fetching courses: $e');
      return [];
    }
  }

  Future<String> _getUserRole(String userId) async {
    final doc = await FirebaseFirestore.instance.collection('Users').doc(userId).get();
    return doc.exists ? (doc.data()?['role'] as String? ?? 'STUDENT').toUpperCase() : 'STUDENT';
  }


  Widget _buildThreadsList() {
    return FutureBuilder<List<ForumThread>>(
      future: _controller.getThreadsForCourse(
        _selectedCourse!.id,
        questionsOnly: _showQuestionsOnly,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No threads found'));
        }

        final threads = snapshot.data!;
        return ListView.builder(
          itemCount: threads.length,
          itemBuilder: (context, index) {
            final thread = threads[index];
            return ThreadCard(
              thread: thread,
              onTap: () => _navigateToThread(thread),
            );
          },
        );
      },
    );
  }

  void _navigateToThread(ForumThread thread) {
    Get.toNamed('/forum/thread', arguments: {
      'threadId': thread.id,
    });
  }

  void _showNewThreadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => NewThreadDialog(
        courseId: _selectedCourse!.id,
        onSubmit: (title, content, isQuestion) async {
          try {
            await _controller.createThread(
              courseId: _selectedCourse!.id,
              title: title,
              content: content,
              isQuestion: isQuestion,
            );
            setState(() {}); // Refresh list
            Get.back();
          } catch (e) {
            Get.snackbar('Error', e.toString());
          }
        },
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Threads'),
        content: TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: const InputDecoration(hintText: 'Search by title or content'),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Implement search
              Get.back();
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}