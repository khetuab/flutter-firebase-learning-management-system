import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/quiz.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../screens/quiz_taking_screen.dart';

class QuizContentView extends StatelessWidget {
  final Quiz quiz;
  final bool dark;

  const QuizContentView({
    super.key,
    required this.quiz,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          quiz.title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.md),
        Row(
          children: [
            Chip(
              label: Text('${quiz.timeLimit} min'),
              backgroundColor: TColors.primary,
            ),
            const SizedBox(width: TSizes.sm),
            Chip(
              label: Text('${quiz.questions.length} questions'),
              backgroundColor: TColors.primary3,
            ),
          ],
        ),
        const SizedBox(height: TSizes.md),
        Text('Passing Score: ${quiz.passingScore}%'),
        const SizedBox(height: TSizes.spaceBtwnSections),
        ElevatedButton(
          onPressed: () {
            Get.to(() => QuizTakingScreen(quiz: quiz));
          },
          child: const Text('Start Quiz'),
        ),
      ],
    );
  }
}