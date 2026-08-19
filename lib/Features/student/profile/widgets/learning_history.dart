import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/profile_controller.dart';

class LearningHistory extends StatelessWidget {
  final ProfileController controller;

  const LearningHistory({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: controller.getCompletedCourses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No completed courses yet'));
        }

        final courses = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return Card(
              child: ListTile(
                title: Text(course['title']),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Completed: ${DateFormat('MMM d, y').format(course['completedAt'])}'),
                    Text('Score: ${course['score'] ?? 'N/A'}'),
                  ],
                ),
                trailing: course['hasCertificate']
                    ? const Icon(Icons.verified, color: Colors.green)
                    : const Icon(Icons.pending, color: Colors.orange),
                onTap: () {
                  // Navigate to certificate if available
                },
              ),
            );
          },
        );
      },
    );
  }
}