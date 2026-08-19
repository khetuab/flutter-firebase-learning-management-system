import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../models/assignment.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_content_controller.dart';

class AssignmentContentView extends StatefulWidget {
  final Assignment assignment;
  final bool dark;

  const AssignmentContentView({
    super.key,
    required this.assignment,
    required this.dark,
  });

  @override
  State<AssignmentContentView> createState() => _AssignmentContentViewState();
}

class _AssignmentContentViewState extends State<AssignmentContentView> {
  final TextEditingController _answerController = TextEditingController();
  final List<String> _attachedFiles = [];
  final CourseContentControllerS _controller = Get.find();
  bool _isSubmitting = false;
  bool _isUploading = false;

  Future<void> _submitAssignment() async {
    if (_answerController.text.isEmpty && _attachedFiles.isEmpty) {
      Get.snackbar('Error', 'Please provide an answer or upload files');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Create submission document
      await FirebaseFirestore.instance.collection('assignmentSubmissions').add({
        'assignmentId': widget.assignment.id,
        'studentId': _controller.currentUserId,
        'answerText': _answerController.text,
        'attachedFiles': _attachedFiles,
        'submittedAt': FieldValue.serverTimestamp(),
        'isGraded': false,
        'courseId': widget.assignment.courseId,
        'moduleId': widget.assignment.moduleId,
      });

      // Mark as complete in progress tracking
      await _controller.markAssignmentComplete(widget.assignment.id);

      Get.snackbar(
        'Success',
        'Assignment submitted successfully',
        backgroundColor: TColors.success,
        colorText: TColors.white,
      );

      // Clear form after submission
      _answerController.clear();
      setState(() => _attachedFiles.clear());
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to submit assignment: ${e.toString()}',
        backgroundColor: TColors.error,
        colorText: TColors.white,
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  // Simulated file upload function - replace with actual file upload logic
  Future<void> _uploadFiles() async {
    setState(() => _isUploading = true);

    // In a real app, you would:
    // 1. Use file_picker to select files
    // 2. Upload to Firebase Storage
    // 3. Get download URLs
    // 4. Add to _attachedFiles list

    // Simulating upload delay
    await Future.delayed(const Duration(seconds: 2));

    // Add simulated file URL
    setState(() {
      _attachedFiles.add('example_file_${_attachedFiles.length + 1}.pdf');
      _isUploading = false;
    });

    Get.snackbar(
      'Success',
      'File uploaded successfully',
      backgroundColor: TColors.success,
      colorText: TColors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Assignment header
          Text(
            widget.assignment.title,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: widget.dark ? TColors.white : TColors.dark,
            ),
          ),
          const SizedBox(height: TSizes.md),

          // Due date chip
          Chip(
            label: Text(
              'Due: ${DateFormat('MMM dd, yyyy').format(widget.assignment.dueDate)}',
              style: GoogleFonts.poppins(color: TColors.white),
            ),
            backgroundColor: TColors.primary,
          ),
          const SizedBox(height: TSizes.md),

          // Instructions section
          Text(
            'Instructions:',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: TSizes.sm),
          Text(
            widget.assignment.instructions,
            style: GoogleFonts.poppins(fontSize: 16),
          ),
          const SizedBox(height: TSizes.md),

          // Reference materials if available
          if (widget.assignment.referenceFiles.isNotEmpty) ...[
            _buildReferenceFiles(),
            const SizedBox(height: TSizes.md),
          ],

          // Submission area
          _buildSubmissionArea(),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Graded results if available
          Obx(() {
            final progress = _controller.assignmentProgress[widget.assignment.id] ?? 0;
            if (progress >= 0.99) {
              return _buildGradedResults();
            }
            return const SizedBox();
          }),
        ],
      ),
    );
  }

  Widget _buildReferenceFiles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reference Materials:',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: TSizes.sm),
        ...widget.assignment.referenceFiles.map((file) => Card(
          margin: const EdgeInsets.only(bottom: TSizes.sm),
          child: ListTile(
            leading: const Icon(Icons.attach_file, color: TColors.primary),
            title: Text(
              file.split('/').last,
              style: GoogleFonts.poppins(),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.download, color: TColors.primary),
              onPressed: () {
                // Implement actual download functionality
                Get.snackbar(
                  'Download',
                  'Starting download for ${file.split('/').last}',
                  backgroundColor: TColors.info,
                  colorText: TColors.white,
                );
              },
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildSubmissionArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Submission:',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: TSizes.sm),

        // Answer text field
        TextField(
          controller: _answerController,
          decoration: InputDecoration(
            hintText: 'Type your answer here...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
            ),
            filled: true,
            fillColor: widget.dark ? TColors.darkerGrey : TColors.light,
          ),
          maxLines: 5,
          minLines: 3,
          style: GoogleFonts.poppins(),
        ),
        const SizedBox(height: TSizes.md),

        // File upload section
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Attached Files:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500), ),
                const SizedBox(height: TSizes.sm),

                // Display attached files
                if (_attachedFiles.isNotEmpty) ...[
              ..._attachedFiles.map((file) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.insert_drive_file, size: 20),
                title: Text(
                  file,
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => setState(() => _attachedFiles.remove(file)),
                ),
              )),
              const SizedBox(height: TSizes.sm),
            ],

            // Upload button
            OutlinedButton.icon(
              icon: _isUploading
                  ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.upload),
              label: Text(_isUploading ? 'Uploading...' : 'Upload Files'),
              onPressed: _isUploading ? null : _uploadFiles,
              style: OutlinedButton.styleFrom(
                foregroundColor: TColors.primary,
                side: BorderSide(color: TColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: TSizes.spaceBtwnSections),

        // Submit button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitAssignment,
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
              padding: const EdgeInsets.symmetric(vertical: TSizes.lg),
            ),
            child: _isSubmitting
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: TColors.white,
                strokeWidth: 2,
              ),
            )
                : Text(
              'Submit Assignment',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradedResults() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('assignmentSubmissions')
          .where('assignmentId', isEqualTo: widget.assignment.id)
          .where('studentId', isEqualTo: _controller.currentUserId)
          .limit(1)
          .get()
          .then((snap) => snap.docs.first),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final submission = snapshot.data!.data() as Map<String, dynamic>;
        if (!submission['isGraded']) {
          return const SizedBox();
        }

        return Card(
          color: widget.dark ? TColors.darkerGrey : TColors.light,
          margin: const EdgeInsets.only(bottom: TSizes.spaceBtwnSections),
          child: Padding(
            padding: const EdgeInsets.all(TSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.grade, color: TColors.success),
                    const SizedBox(width: TSizes.sm),
                    Text(
                      'Graded Assignment',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TSizes.md),

                // Grade display
                Row(
                  children: [
                    Text(
                      'Score: ',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${submission['score']?.toStringAsFixed(1) ?? '--'}/${widget.assignment.maxScore}',
                      style: GoogleFonts.poppins(
                        color: TColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TSizes.sm),

                // Feedback if available
                if (submission['feedback'] != null && submission['feedback'].toString().isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: TSizes.sm),
                  Text(
                    'Instructor Feedback:',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: TSizes.sm),
                  Text(
                    submission['feedback'],
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                ],

                // Submitted files if available
                if (submission['attachedFiles'] != null && (submission['attachedFiles'] as List).isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: TSizes.sm),
                  Text(
                    'Your Submitted Files:',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: TSizes.sm),
                  ...(submission['attachedFiles'] as List).map((file) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.insert_drive_file, size: 20),
                    title: Text(
                      file.toString().split('/').last,
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.download, size: 20),
                      onPressed: () {
                        // Implement download functionality
                      },
                    ),
                  )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }
}