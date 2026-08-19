import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/Features/student/courses/widgets/video_control_widget.dart';

import '../../../../models/lesson.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../screens/notes_panel.dart';
import 'progress_tracker.dart';

class LessonContentView extends StatelessWidget {
  final Lesson lesson;
  final bool dark;

  const LessonContentView({
    super.key,
    required this.lesson,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lesson.title,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.md),

        // Video Player
        if (lesson.videoUrl.isNotEmpty) ...[
          VideoPlayerWidget(videoUrl: lesson.videoUrl),
          const SizedBox(height: TSizes.md),
         // const VideoControls(),
          const SizedBox(height: TSizes.md),
        ],

        // Lesson Description
        Text(
          lesson.description,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: dark ? TColors.lightGrey : TColors.darkGrey,
          ),
        ),
        const SizedBox(height: TSizes.md),

        // Attachments
        if (lesson.downloadables.isNotEmpty) ...[
          _buildAttachmentsSection(),
          const SizedBox(height: TSizes.md),
        ],

        // Notes Panel
        NotesPanel(lessonId: lesson.id, parentContext: context,),
        const SizedBox(height: TSizes.spaceBtwnSections),

        // Progress Tracker
        ProgressTracker(lessonId: lesson.id),
      ],
    );
  }

  Widget _buildAttachmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attachments:',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.sm),
        ...lesson.downloadables.map((file) => ListTile(
          leading: const Icon(Icons.attach_file),
          title: Text(
            file.split('/').last,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: dark ? TColors.lightGrey : TColors.darkGrey,
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // Implement download
            },
          ),
        )),
      ],
    );
  }
}