import 'package:flutter/material.dart';

import '../../../../models/module.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class ModuleEditor extends StatelessWidget {
  final Module module;

  const ModuleEditor({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Module',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: TColors.primary,
              )),
          SizedBox(height: TSizes.spaceBtwnSections),
          TextFormField(
            initialValue: module.title,
            decoration: InputDecoration(
              labelText: 'Module Title',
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
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}