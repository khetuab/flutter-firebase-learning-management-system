import 'package:flutter/material.dart';
import '../../../../models/lesson.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class LessonEditor extends StatelessWidget {
  final Lesson lesson;

  const LessonEditor({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Lesson',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: TColors.primary,
              )),
          SizedBox(height: TSizes.spaceBtwnSections),
          TextFormField(
            initialValue: lesson.title,
            decoration: InputDecoration(
              labelText: 'Lesson Title',
              border: OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: TColors.primary),
              ),
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),
          TextFormField(
            initialValue: lesson.videoUrl,
            decoration: InputDecoration(
              labelText: 'Video URL',
              border: OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: TColors.primary),
              ),
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),
          TextFormField(
            initialValue: lesson.description,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: TColors.primary),
              ),
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: TColors.primary,
            ),
            child: const Text('Save Lesson'),
          ),
        ],
      ),
    );
  }
}