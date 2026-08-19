import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../models/assignment.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_content_controller.dart';

class AssignmentEditorController extends GetxController {
  final Assignment assignment;
  final RxList<String> referenceFiles = <String>[].obs;
  final titleController = TextEditingController();
  final instructionsController = TextEditingController();
  final maxScoreController = TextEditingController();
  final dueDate = Rx<DateTime>(DateTime.now());
  final isLoading = false.obs;


  AssignmentEditorController(this.assignment) {
    _initialize();
  }

  void _initialize() {
    titleController.text = assignment.title;
    instructionsController.text = assignment.instructions;
    maxScoreController.text = assignment.maxScore.toString();
    dueDate.value = assignment.dueDate;
    referenceFiles.assignAll(assignment.referenceFiles);
  }

  Future<void> addFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx'],
      );

      if (result != null) {
        isLoading(true);
        if (kIsWeb) {
          for (final file in result.files) {
            final downloadUrl = await _uploadFile(
              fileName: file.name,
              bytes: file.bytes!,
            );
            if (downloadUrl != null) {
              referenceFiles.add(downloadUrl);
            }
          }
        } else {
          for (final path in result.paths.whereType<String>()) {
            final file = File(path);
            final downloadUrl = await _uploadFile(
              fileName: file.path.split('/').last,
              file: file,
            );
            if (downloadUrl != null) {
              referenceFiles.add(downloadUrl);
            }
          }
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick files: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading(false);
    }
  }

  Future<String?> _uploadFile({
    required String fileName,
    File? file,
    Uint8List? bytes,
  }) async {
    try {
      const cloudName = 'deygdefma';
      const uploadPreset = 'unsigned_uploads';
      const uploadUrl = 'https://api.cloudinary.com/v1_1/$cloudName/auto/upload';

      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.fields['upload_preset'] = uploadPreset;

      final uniqueFileName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';

      if (file != null) {
        request.files.add(await http.MultipartFile.fromPath('file', file.path, filename: uniqueFileName));
      } else if (bytes != null) {
        request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: uniqueFileName));
      }

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(resBody);
        return data['secure_url']; // Public URL
      } else {
        final error = json.decode(resBody);
        Get.snackbar('Upload Failed', error['error']['message'] ?? 'Unknown error',
            backgroundColor: Colors.red, colorText: Colors.white);
        return null;
      }
    } catch (e) {
      Get.snackbar('Upload Failed', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
      return null;
    }
  }

  void removeFile(int index) {
    referenceFiles.removeAt(index);
  }

  Future<void> selectDueDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dueDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: TColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != dueDate.value) {
      dueDate.value = picked;
    }
  }

  Future<void> saveAssignment() async {
    try {
      // Validate inputs
      if (titleController.text.isEmpty) {
        throw 'Please enter an assignment title';
      }

      if (instructionsController.text.isEmpty) {
        throw 'Please enter instructions';
      }

      final maxScore = int.tryParse(maxScoreController.text);
      if (maxScore == null || maxScore <= 0) {
        throw 'Please enter a valid max score (greater than 0)';
      }

      if (dueDate.value.isBefore(DateTime.now())) {
        throw 'Due date must be in the future';
      }

      // Create updated assignment
      final updatedAssignment = assignment.copyWith(
        title: titleController.text,
        instructions: instructionsController.text,
        dueDate: dueDate.value,
        maxScore: maxScore,
        referenceFiles: referenceFiles.toList(),
      );

      // Get the main controller instance
      final courseContentController = Get.find<CourseContentController>();
      await courseContentController.updateAssignment(updatedAssignment);

      Get.back(); // Close the editor after successful save
      Get.snackbar('Success', 'Assignment saved successfully',
          backgroundColor: TColors.primary, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    instructionsController.dispose();
    maxScoreController.dispose();
    super.onClose();
  }
}

class AssignmentEditor extends StatelessWidget {
  final Assignment assignment;

  const AssignmentEditor({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssignmentEditorController(assignment));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignment Editor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: controller.saveAssignment,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Field
              TextFormField(
                controller: controller.titleController,
                decoration: InputDecoration(
                  labelText: 'Assignment Title',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),

              // Instructions Field
              TextFormField(
                controller: controller.instructionsController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Instructions',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnInputFields),

              // Due Date & Max Score Row
              Row(
                children: [
                  // Due Date Picker
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.selectDueDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Due Date',
                          border: const OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: TColors.primary),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(() => Text(
                              DateFormat.yMMMd().format(controller.dueDate.value),
                            )),
                            const Icon(Icons.calendar_today, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: TSizes.spaceBtwnInputFields),

                  // Max Score Field
                  Expanded(
                    child: TextFormField(
                      controller: controller.maxScoreController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Max Score',
                        border: const OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: TColors.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwnSections),

              // Reference Files Section
              Text('Reference Files',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: TColors.primary,
                  )),
              const SizedBox(height: TSizes.spaceBtwnItems),

              // File List
              Obx(() => controller.referenceFiles.isEmpty
                  ? const Text('No reference files added',
                  style: TextStyle(color: Colors.grey))
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.referenceFiles.length,
                itemBuilder: (context, index) {
                  final fileUrl = controller.referenceFiles[index];
                  final fileName = fileUrl.split('/').last.split('?').first;

                  return ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(fileName, overflow: TextOverflow.ellipsis),
                    subtitle: kIsWeb ? null : Text(fileUrl),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => controller.removeFile(index),
                    ),
                    onTap: () {
                      // You could add functionality to view/download the file
                    },
                  );
                },
              )),
              const SizedBox(height: TSizes.spaceBtwnItems),

              // Add File Button
              OutlinedButton.icon(
                onPressed: controller.addFiles,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: TColors.primary),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add Reference File'),
              ),
              const SizedBox(height: TSizes.spaceBtwnSections),

              // Save Button
              Center(
                child: ElevatedButton(
                  onPressed: controller.saveAssignment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: TSizes.defaultSpace,
                      vertical: TSizes.md,
                    ),
                  ),
                  child: const Text('Save Assignment',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}