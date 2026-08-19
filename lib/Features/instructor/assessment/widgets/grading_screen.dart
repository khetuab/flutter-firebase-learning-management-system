import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/assignment.dart';
import '../../../../models/quiz.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/assessment_controller.dart';
import '../models/assessment.dart';
import '../widgets/grade_input_field.dart';
import '../widgets/submission_viewer.dart';

class GradingScreen extends StatelessWidget {
  final dynamic assessment;
  final bool isQuiz;

  const GradingScreen({required this.assessment, required this.isQuiz});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    final submissionsCount = assessment is Assignment
        ? (assessment as Assignment).submissionsCount
        : (assessment as Quiz).submissionsCount;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Grade ${isQuiz ? 'Quiz' : 'Assignment'}',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: TColors.primary,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(isDesktop ? 16 : 8),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      assessment.title,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: TColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Submissions: $submissionsCount',
                      style: GoogleFonts.poppins(fontSize: 14, color: TColors.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildSubmissionList(submissionsCount)),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmissionList(int submissionsCount) {
    final controller = Get.find<AssessmentController>();
    Future<Map<String, String>> _fetchStudentNames(List<Submission> submissions) async {
      final studentIds = submissions.map((s) => s.studentId).toSet().toList();
      final usersCollection = FirebaseFirestore.instance.collection('Users');

      final batches = await Future.wait(
        studentIds.map((id) => usersCollection.doc(id).get()),
      );

      final nameMap = <String, String>{};
      for (final doc in batches) {
        if (doc.exists) {
          final data = doc.data();
          final name = data?['firstName'] ?? 'Unnamed';
          nameMap[doc.id] = name;
        }
      }
      return nameMap;
    }

    return FutureBuilder<List<Submission>>(
      future: controller.getSubmissions(assessment.id, isQuiz: isQuiz),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: TColors.primary));
        }

        if (snapshot.hasError) {
          return _buildMessageCard(
            icon: Icons.error_outline,
            title: 'Error loading submissions',
            subtitle: '${snapshot.error}',
            color: TColors.error,
            onRetry: () => controller.getSubmissions(assessment.id, isQuiz: isQuiz),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildMessageCard(
            icon: Icons.assignment_outlined,
            title: 'No submissions found',
            subtitle: 'Assessment ID: ${assessment.id}\nExpected: $submissionsCount submissions',
            color: TColors.grey,
          );
        }

        // Preload student names
        final submissions = snapshot.data!;
        return FutureBuilder<Map<String, String>>(
          future: _fetchStudentNames(submissions),
          builder: (context, nameSnapshot) {
            if (nameSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: TColors.primary));
            }

            final nameMap = nameSnapshot.data ?? {};

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Showing ${submissions.length} of $submissionsCount submissions',
                  style: GoogleFonts.poppins(fontSize: 12, color: TColors.primary),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: submissions.length,
                    itemBuilder: (context, index) {
                      return _buildSubmissionCard(submissions[index], nameMap);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.all(24),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 48),
              const SizedBox(height: 12),
              Text(title, style: GoogleFonts.poppins(fontSize: 18)),
              if (subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 12, color: TColors.darkGrey)),
                ),
              if (onRetry != null)
                ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.primary,
                  ),
                  child: Text('Retry', style: GoogleFonts.poppins(color: Colors.white)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmissionCard(Submission submission, Map<String, String> nameMap) {
    final controller = Get.find<AssessmentController>();
    final studentName = nameMap[submission.studentId] ?? 'Unknown';

    // Determine max score based on assessment type
    double maxScore;
    if (isQuiz) {
      // For quizzes, use 100 as max score (percentage)
      maxScore = 100.0;
    } else {
      // For assignments, use the assignment's maxScore or default to 100
      maxScore = (assessment is Assignment)
          ? (assessment as Assignment).maxScore?.toDouble() ?? 100.0
          : 100.0;
    }

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: TSizes.md),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: TColors.primary.withOpacity(0.1),
                child: const Icon(Icons.person, color: TColors.primary),
              ),
              title: Text(
                'Student Name: $studentName',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 14
                ),
              ),
              subtitle: Text(
                'Submitted: ${DateFormat('MMM dd, yyyy - hh:mm a').format(submission.submittedAt)}',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: TColors.darkGrey
                ),
              ),
            ),
            Divider(color: TColors.grey.withOpacity(0.3)),
            const SizedBox(height: TSizes.sm),
            Text(
                'Submission Content:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)
            ),
            const SizedBox(height: TSizes.sm),
            SubmissionViewer(submission: submission),
            const SizedBox(height: TSizes.spaceBtwnItems),
            GradeInputField(
              initialScore: submission.score ?? 0, // Handle null score
              initialFeedback: submission.feedback,
              maxScore: maxScore, // Pass the calculated max score
              onSubmit: (score, feedback) {
                controller.gradeSubmission(
                  submissionId: submission.id,
                  score: score,
                  feedback: feedback,
                  isQuiz: isQuiz,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}