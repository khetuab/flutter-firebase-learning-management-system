import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/lesson.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_content_controller.dart';
import '../widgets/video_control_widget.dart';
import 'notes_panel.dart';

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
    final controller = Get.find<CourseContentControllerS>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lesson Header with Progress
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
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
                    const SizedBox(height: TSizes.sm),
                    Obx(() {
                      final progress = controller.lessonProgress[lesson.id] ?? 0;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
                            color: TColors.primary,
                            minHeight: 6,
                          ),
                          const SizedBox(height: TSizes.xs),
                          Text(
                            '${(progress * 100).toStringAsFixed(1)}% completed',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: dark ? TColors.lightGrey : TColors.darkGrey,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
              // Bookmark button
              Obx(() {
                final isBookmarked = controller.bookmarkedLessons.contains(lesson.id);
                return IconButton(
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: TColors.primary,
                  ),
                  onPressed: () => controller.toggleBookmark(lesson.id),
                );
              }),
            ],
          ),
          const SizedBox(height: TSizes.md),

          // Video Player with Progress Tracking
          if (lesson.videoUrl.isNotEmpty) ...[
            VideoPlayerWidget(
              key: ValueKey(lesson.videoUrl), // Add key to force rebuild when video changes
              videoUrl: lesson.videoUrl,
              // onProgressChanged: (progress) {
              //   controller.updateLessonProgress(lesson.id, progress);
              // },
            ),
            const SizedBox(height: TSizes.md),
           // const VideoControls(),
            const SizedBox(height: TSizes.md),
          ],

          // Lesson Description
          Text(
            'Description',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: dark ? TColors.white : TColors.dark,
            ),
          ),
          const SizedBox(height: TSizes.sm),
          Text(
            lesson.description,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: dark ? TColors.lightGrey : TColors.darkGrey,
            ),
          ),
          const SizedBox(height: TSizes.md),

          // Attachments Section
          if (lesson.downloadables.isNotEmpty) ...[
            _buildAttachmentsSection(),
            const SizedBox(height: TSizes.md),
          ],

          // Notes Panel
          NotesPanel(lessonId: lesson.id, parentContext: context,),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Completion Controls
          _buildCompletionControls(controller),
        ],
      ),
    );
  }

  Widget _buildAttachmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resources',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: dark ? TColors.white : TColors.dark,
          ),
        ),
        const SizedBox(height: TSizes.sm),
        Card(
          color: dark ? TColors.darkerGrey : TColors.light,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(TSizes.sm),
            child: Column(
              children: lesson.downloadables.map((file) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  _getFileIcon(file),
                  color: TColors.primary,
                ),
                title: Text(
                  file.split('/').last,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: dark ? TColors.lightGrey : TColors.darkGrey,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  color: TColors.primary,
                  onPressed: () => _downloadFile(file),
                ),
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionControls(CourseContentControllerS controller) {
    return Obx(() {
      final isCompleted = (controller.lessonProgress[lesson.id] ?? 0) >= 0.99;
      final hasNextLesson = controller.hasNextLesson(lesson.id);

      return Column(
        children: [
          Divider(color: dark ? TColors.darkerGrey : TColors.grey),
          const SizedBox(height: TSizes.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              // For smaller screens, stack buttons vertically
              if (constraints.maxWidth < 400) {
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => controller.markLessonComplete(lesson.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isCompleted ? Colors.green : TColors.primary,
                          foregroundColor: TColors.white,
                        ),
                        child: Text(isCompleted ? 'Completed ✓' : 'Mark as Complete'),
                      ),
                    ),
                    if (hasNextLesson) ...[
                      const SizedBox(height: TSizes.sm),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => controller.navigateToNextLesson(lesson.id),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Next Lesson',
                                style: GoogleFonts.poppins(
                                  color: TColors.primary,
                                ),
                              ),
                              const SizedBox(width: TSizes.xs),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: TColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              }

              // For larger screens, use horizontal layout
              return Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => controller.markLessonComplete(lesson.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCompleted ? Colors.green : TColors.primary,
                        foregroundColor: TColors.white,
                      ),
                      child: Text(isCompleted ? 'Completed ✓' : 'Mark as Complete'),
                    ),
                  ),
                  if (hasNextLesson) ...[
                    const SizedBox(width: TSizes.sm),
                    TextButton(
                      onPressed: () => controller.navigateToNextLesson(lesson.id),
                      child: Row(
                        children: [
                          Text(
                            'Next Lesson',
                            style: GoogleFonts.poppins(
                              color: TColors.primary,
                            ),
                          ),
                          const SizedBox(width: TSizes.xs),
                          Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: TColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      );
    });
  }

  IconData _getFileIcon(String file) {
    final extension = file.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'zip':
      case 'rar':
        return Icons.archive;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _downloadFile(String fileUrl) async {
    // TODO: Implement file download functionality
    Get.snackbar(
      'Download Started',
      'Downloading ${fileUrl.split('/').last}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}