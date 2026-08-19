import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';

class GradeInputField extends StatefulWidget {
  final double maxScore;  // Changed to double
  final double? initialScore;
  final String? initialFeedback;
  final Function(double score, String feedback) onSubmit;

  const GradeInputField({
    super.key,
    required this.maxScore,
    this.initialScore,
    this.initialFeedback,
    required this.onSubmit,
  });

  @override
  State<GradeInputField> createState() => _GradeInputFieldState();
}

class _GradeInputFieldState extends State<GradeInputField> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  late double _currentScore;

  @override
  void initState() {
    super.initState();
    // Ensure initial score is within valid range
    _currentScore = (widget.initialScore ?? 0).clamp(0, widget.maxScore);
    _feedbackController.text = widget.initialFeedback ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grade Submission',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: TColors.primary,
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnItems),

          // Score Section
          Card(
            elevation: 0,
            color: isDark ? TColors.darkerGrey : TColors.light,
            child: Padding(
              padding: const EdgeInsets.all(TSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Score',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${_currentScore.toStringAsFixed(1)}/${widget.maxScore.toInt()}',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: TColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TSizes.sm),
                  Slider(
                    value: _currentScore,
                    min: 0,
                    max: widget.maxScore,
                    divisions: widget.maxScore.toInt(),
                    label: _currentScore.toStringAsFixed(1),
                    activeColor: TColors.primary,
                    inactiveColor: TColors.grey,
                    onChanged: (value) => setState(() => _currentScore = value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Feedback Section
          Text(
            'Feedback',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: TSizes.sm),
          TextFormField(
            controller: _feedbackController,
            maxLines: 4,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter your feedback here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
              ),
              filled: true,
              fillColor: isDark ? TColors.dark : TColors.white,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please provide feedback';
              }
              return null;
            },
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                padding: const EdgeInsets.symmetric(vertical: TSizes.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TSizes.borderradiuslg),
                ),
              ),
              onPressed: _submitGrade,
              child: Text(
                'Submit Grade',
                style: GoogleFonts.poppins(
                  color: TColors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitGrade() {
    if (_formKey.currentState!.validate()) {
      widget.onSubmit(_currentScore, _feedbackController.text.trim());
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
}