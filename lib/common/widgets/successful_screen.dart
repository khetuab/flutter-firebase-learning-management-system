import 'package:flutter/material.dart';
import 'package:learning_management_system/common/widgets/spacing_style.dart';
import 'package:lottie/lottie.dart'; // Import Lottie
import '../../utils/constants/sizes.dart';
import '../../utils/constants/text_strings.dart';
import '../../utils/helper/helper_functions.dart';

class SuccessfulScreen extends StatelessWidget {
  const SuccessfulScreen({
    super.key,
    required this.lottieAnimation,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final String lottieAnimation; // Lottie animation
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: TSpacingStyle.paddingWithAppBarHeight * 2,
          child: Column(
            children: [
              // Lottie Animation
              Lottie.asset(
                lottieAnimation,
                width: THelperFunctions.screenWidth() * 0.6, // Adjust size as needed
              ),
              const SizedBox(height: TSizes.spaceBtwnSections),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TSizes.spaceBtwnItems),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: TSizes.spaceBtwnSections),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPressed,
                  child: const Text(TTexts.tcontinue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
