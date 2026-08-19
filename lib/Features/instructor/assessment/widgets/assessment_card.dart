import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../models/assignment.dart';
import '../../../../models/quiz.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import 'grading_screen.dart';

class AssessmentCard extends StatelessWidget {
  final dynamic assessment;
  final bool isQuiz;

  const AssessmentCard({required this.assessment, required this.isQuiz});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dueDate = isQuiz
        ? (assessment as Quiz).timeLimit
        : (assessment as Assignment).dueDate;

    return Card(
      elevation: 1,
      color: Colors.white,
      margin: EdgeInsets.only(bottom: TSizes.sm),
      child: ListTile(
        tileColor: Colors.white,
        contentPadding: EdgeInsets.all(TSizes.md),
        title: Text(
          assessment.title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: TColors.primary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isQuiz ? 'Quiz' : 'Assignment',
              style: GoogleFonts.poppins(),
            ),
            Text(
              'Due: ${DateFormat('MMM dd, yyyy')}',
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.grading, color: TColors.primary),
          onPressed: () => Get.to(() => GradingScreen(
            assessment: assessment,
            isQuiz: isQuiz,
          )),
        ),
      ),
    );
  }
}