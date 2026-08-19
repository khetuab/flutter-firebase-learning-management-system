import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../models/assessment.dart';

class SubmissionViewer extends StatelessWidget {
  final Submission submission;

  const SubmissionViewer({super.key, required this.submission});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      color: isDark ? TColors.darkerGrey : TColors.light,
      child: Padding(
        padding: EdgeInsets.all(TSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Submission Type Header
            Text(
              submission.quizId.isEmpty ? 'Assignment Submission' : 'Quiz Answers',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: TColors.primary,
              ),
            ),
            Divider(color: TColors.grey),
            // Text Answer (if exists)
            if (submission.answerText?.isNotEmpty ?? false)
              Padding(
                padding: EdgeInsets.only(bottom: TSizes.md),
                child: Text(
                  submission.answerText!,
                  style: GoogleFonts.poppins(),
                ),
              ),
            // Attached Files (if exist)
            if (submission.attachedFiles?.isNotEmpty ?? false)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attached Files:',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: TSizes.sm),
                  Wrap(
                    spacing: TSizes.sm,
                    children: submission.attachedFiles!.map((url) =>
                        Chip(
                          label: Text(
                            url.split('/').last,
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          backgroundColor: TColors.primary.withOpacity(0.1),
                        ),
                    ).toList(),
                  ),
                ],
              ),
            // Existing Grade (if graded)
            if (submission.isGraded)
              Padding(
                padding: EdgeInsets.only(top: TSizes.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Grade: ${submission.score}/${submission.quizId.isEmpty ? '--' : '100'}',
                      style: GoogleFonts.poppins(
                        color: TColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (submission.feedback?.isNotEmpty ?? false)
                      Padding(
                        padding: EdgeInsets.only(top: TSizes.sm),
                        child: Text(
                          'Feedback: ${submission.feedback}',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}