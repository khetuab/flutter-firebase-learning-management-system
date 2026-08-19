import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../models/quiz.dart';
import '../../../../models/quiz_question.dart';
import '../controllers/course_content_controller.dart';

class QuizEditor extends StatefulWidget {
  final Quiz quiz;

  const QuizEditor({super.key, required this.quiz});

  @override
  State<QuizEditor> createState() => _QuizEditorState();
}

class _QuizEditorState extends State<QuizEditor> {
  late TextEditingController _titleController;
  late TextEditingController _timeLimitController;
  late TextEditingController _passingScoreController;
  late List<QuizQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.quiz.title);
    _timeLimitController = TextEditingController(text: widget.quiz.timeLimit.toString());
    _passingScoreController = TextEditingController(text: widget.quiz.passingScore.toString());
    _questions = List.from(widget.quiz.questions);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edit Quiz',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: TColors.primary,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Basic Quiz Info
          TextFormField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Quiz Title',
              border: const OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: TColors.primary),
              ),
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwnInputFields),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _timeLimitController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Time Limit (minutes)',
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: TColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: TSizes.spaceBtwnInputFields),
              Expanded(
                child: TextFormField(
                  controller: _passingScoreController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Passing Score (%)',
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

          // Questions Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Questions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: TColors.primary,
                  )),
              IconButton(
                onPressed: _addNewQuestion,
                icon: Icon(Icons.add, color: TColors.primary),
              ),
            ],
          ),
          const SizedBox(height: TSizes.spaceBtwnItems),

          // Questions List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              return _buildQuestionCard(_questions[index], index);
            },
          ),
          const SizedBox(height: TSizes.spaceBtwnSections),

          // Save Button
          Center(
            child: ElevatedButton(
              onPressed: _saveQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: TColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: TSizes.defaultSpace,
                  vertical: TSizes.md,
                ),
              ),
              child: const Text('Save Quiz', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuizQuestion question, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: TSizes.spaceBtwnItems),
      child: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Question ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeQuestion(index),
                ),
              ],
            ),
            TextFormField(
              initialValue: question.question,
              decoration: InputDecoration(
                labelText: 'Question Text',
                border: const OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: TColors.primary),
                ),
              ),
              onChanged: (value) {
                _updateQuestion(index, question.copyWith(question: value));
              },
            ),
            const SizedBox(height: TSizes.spaceBtwnInputFields),

            // Question Type
            DropdownButtonFormField<String>(
              value: question.type,
              decoration: InputDecoration(
                labelText: 'Question Type',
                border: const OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: TColors.primary),
                ),
              ),
              items: ['MCQ', 'TrueFalse', 'ShortAnswer'].map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  _updateQuestion(
                    index,
                    question.copyWith(
                      type: value,
                      options: value == 'MCQ' ? ['', '', '', ''] : [],
                      correctOptionIndex: value == 'MCQ' ? 0 : null,
                      correctAnswer: value != 'MCQ' ? '' : null,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: TSizes.spaceBtwnInputFields),

            // Options (for MCQ)
            if (question.type == 'MCQ') ...[
              const Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: TSizes.spaceBtwnItems),
              ...question.options.asMap().entries.map((entry) {
                final optionIndex = entry.key;
                final option = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: TSizes.spaceBtwnItems),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: option,
                          decoration: InputDecoration(
                            labelText: 'Option ${optionIndex + 1}',
                            border: const OutlineInputBorder(),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: TColors.primary),
                            ),
                          ),
                          onChanged: (value) {
                            final newOptions = List<String>.from(question.options);
                            newOptions[optionIndex] = value;
                            _updateQuestion(
                              index,
                              question.copyWith(options: newOptions),
                            );
                          },
                        ),
                      ),
                      Radio<int>(
                        value: optionIndex,
                        groupValue: question.correctOptionIndex,
                        onChanged: (value) {
                          _updateQuestion(
                            index,
                            question.copyWith(correctOptionIndex: value),
                          );
                        },
                        activeColor: TColors.primary,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],

            // Correct Answer (for non-MCQ)
            if (question.type != 'MCQ') ...[
              TextFormField(
                initialValue: question.correctAnswer,
                decoration: InputDecoration(
                  labelText: question.type == 'TrueFalse'
                      ? 'Correct Answer (True/False)'
                      : 'Correct Answer',
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: TColors.primary),
                  ),
                ),
                onChanged: (value) {
                  _updateQuestion(
                    index,
                    question.copyWith(correctAnswer: value),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _addNewQuestion() {
    setState(() {
      _questions.add(QuizQuestion(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        quizId: widget.quiz.id,
        question: 'New Question',
        type: 'MCQ',
        options: ['', '', '', ''],
        correctOptionIndex: 0,
        score: 1,
      ));
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  void _updateQuestion(int index, QuizQuestion updatedQuestion) {
    setState(() {
      _questions[index] = updatedQuestion;
    });
  }

  void _saveQuiz() {
    // Validate inputs
    if (_titleController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter a quiz title',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final timeLimit = int.tryParse(_timeLimitController.text);
    if (timeLimit == null || timeLimit <= 0) {
      Get.snackbar('Error', 'Please enter a valid time limit (greater than 0)',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final passingScore = int.tryParse(_passingScoreController.text);
    if (passingScore == null || passingScore <= 0 || passingScore > 100) {
      Get.snackbar('Error', 'Please enter a valid passing score (1-100)',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (_questions.isEmpty) {
      Get.snackbar('Error', 'Please add at least one question',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    // Create updated quiz with moduleId
    final updatedQuiz = widget.quiz.copyWith(
      title: _titleController.text,
      timeLimit: timeLimit,
      passingScore: passingScore,
      questions: _questions,
      totalQuestions: _questions.length, // Update question count
    );

    // Get the controller instance
    final controller = Get.find<CourseContentController>();

    // Call the controller's update method
    controller.updateQuiz(updatedQuiz).then((_) {
      // Optional: Navigate back or perform other actions after successful save
      Get.back(); // Close the editor if successful
    });
  }
}