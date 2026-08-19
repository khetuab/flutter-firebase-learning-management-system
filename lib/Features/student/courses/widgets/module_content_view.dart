import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/module.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class ModuleContentView extends StatelessWidget {
  final Module module;
  final bool dark;

  const ModuleContentView({
    super.key,
    required this.module,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          module.title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.md),
        Text(
          'This module contains:',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: dark ? TColors.lightGrey : TColors.darkGrey,
          ),
        ),
        const SizedBox(height: TSizes.sm),
        if (module.lessons.isNotEmpty) ...[
          Text('• ${module.lessons.length} Lessons'),
        ],
        if (module.quizzes.isNotEmpty) ...[
          Text('• ${module.quizzes.length} Quizzes'),
        ],
        if (module.assignments.isNotEmpty) ...[
          Text('• ${module.assignments.length} Assignments'),
        ],
      ],
    );
  }
}