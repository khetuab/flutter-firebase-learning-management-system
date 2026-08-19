import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/colors.dart';
import '../../../../utils/helper/helper_functions.dart';

class ProgressTracker extends StatelessWidget {
  final String lessonId;
  final RxBool _isBookmarked = false.obs;

  ProgressTracker({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(() => IconButton(
          icon: Icon(
            _isBookmarked.value ? Icons.bookmark : Icons.bookmark_border,
            color: TColors.primary,
          ),
          onPressed: _toggleBookmark,
        )),
        ElevatedButton(
          onPressed: _markAsComplete,
          child: const Text('Mark as Complete'),
        ),
      ],
    );
  }

  void _toggleBookmark() {
    _isBookmarked.toggle();
    Get.snackbar(
      _isBookmarked.value ? 'Bookmarked' : 'Removed Bookmark',
      _isBookmarked.value ? 'Bookmarked this lesson' : 'Bookmark removed',
    );
  }

  void _markAsComplete() {
    Get.snackbar('Completed', 'Lesson marked as complete');
  }
}