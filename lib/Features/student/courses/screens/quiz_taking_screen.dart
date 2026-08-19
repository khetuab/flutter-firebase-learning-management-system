import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/quiz.dart';
import '../../../../models/quiz_question.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controllers/course_content_controller.dart';
import '../models/quiz_submission.dart';

class QuizTakingScreen extends StatefulWidget {
  final Quiz quiz;

  const QuizTakingScreen({super.key, required this.quiz});

  @override
  State<QuizTakingScreen> createState() => _QuizTakingScreenState();
}

class _QuizTakingScreenState extends State<QuizTakingScreen> {
  late List<QuizQuestion> _questions;
  late Map<int, dynamic> _userAnswers;
  late int _currentQuestionIndex;
  late Duration _remainingTime;
  late Timer? _timer;
  final CourseContentControllerS _controller = Get.find();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _initializeQuizData();
    _startTimer();
  }

  void _initializeQuizData() {
    try {
      _questions = List.from(widget.quiz.questions);
      _userAnswers = {};
      _currentQuestionIndex = 0;
      _remainingTime = Duration(minutes: widget.quiz.timeLimit);
    } catch (e, stackTrace) {
      developer.log(
        'Failed to initialize quiz data',
        error: e,
        stackTrace: stackTrace,
        name: 'QuizTakingScreen',
      );
      Get.snackbar(
        'Error',
        'Failed to load quiz questions',
        backgroundColor: TColors.error,
        colorText: TColors.white,
      );
      Get.back();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime.inSeconds > 0) {
          _remainingTime -= const Duration(seconds: 1);
        } else {
          _timer?.cancel();
          _submitQuiz();
        }
      });
    });
  }

  Future<void> _submitQuiz() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);
    _timer?.cancel();

    try {
      // Calculate score
      final scoreData = _calculateScore();
      final score = scoreData['score'] as int;
      final correctAnswers = scoreData['correctAnswers'] as int;
      final passed = score >= widget.quiz.passingScore;

      // Save quiz submission
      await _saveQuizResults(score, correctAnswers);

      // Update progress if passed
      if (passed) {
        await _controller.updateQuizProgress(widget.quiz.id, 1.0);
      }

      // Show results dialog
      await _showResultsDialog(score, correctAnswers, passed);
    } catch (e, stackTrace) {
      developer.log(
        'Quiz submission failed',
        error: e,
        stackTrace: stackTrace,
        name: 'QuizTakingScreen',
      );
      Get.snackbar(
        'Error',
        'Failed to submit quiz: ${e.toString()}',
        backgroundColor: TColors.error,
        colorText: TColors.white,
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Map<String, dynamic> _calculateScore() {
    int correctAnswers = 0;
    for (int i = 0; i < _questions.length; i++) {
      final question = _questions[i];
      final userAnswer = _userAnswers[i];

      if (question.type == 'MCQ') {
        if (userAnswer == question.correctOptionIndex) {
          correctAnswers++;
        }
      } else {
        if (userAnswer?.toString().toLowerCase() ==
            question.correctAnswer?.toString().toLowerCase()) {
          correctAnswers++;
        }
      }
    }

    final score = (correctAnswers / _questions.length * 100).round();
    return {'score': score, 'correctAnswers': correctAnswers};
  }

  Future<void> _saveQuizResults(int score, int correctAnswers) async {
    try {
      // Create submission using the new model
      final submission = QuizSubmission(
        id: '', // Firestore will generate this
        quizId: widget.quiz.id,
        studentId: _controller.currentUserId,
        answers: _userAnswers, // This uses int keys
        score: score.toDouble(),
        correctAnswers: correctAnswers,
        totalQuestions: _questions.length,
        submittedAt: DateTime.now(),
        isGraded: true,
        courseId: widget.quiz.courseId,
        moduleId: widget.quiz.moduleId,
      );

      await FirebaseFirestore.instance
          .collection('quizSubmissions')
          .add(submission.toFirestore());
    } catch (e, stackTrace) {
      developer.log(
        'Failed to save quiz results',
        error: e,
        stackTrace: stackTrace,
        name: 'QuizTakingScreen',
      );
      rethrow;
    }
  }
  Future<void> _showResultsDialog(
      int score,
      int correctAnswers,
      bool passed,
      ) async {
    await Get.dialog(
      AlertDialog(
        title: Text(
          'Quiz Results',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Score: $score%',
              style: GoogleFonts.poppins(
                fontSize: 24,
                color: passed ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: TSizes.sm),
            Text(
              passed ? 'Congratulations! You passed!' : 'Try again to pass',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: TSizes.md),
            Text(
              '${correctAnswers} out of ${_questions.length} correct',
              style: GoogleFonts.poppins(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Return to previous screen
            },
            style: TextButton.styleFrom(
              foregroundColor: TColors.primary,
            ),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "${duration.inHours > 0 ? '${twoDigits(duration.inHours)}:' : ''}$minutes:$seconds";
  }

  Future<List<QuizSubmission>> getQuizSubmissions(String quizId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('quizSubmissions')
        .where('quizId', isEqualTo: quizId)
        .get();

    return snapshot.docs
        .map((doc) => QuizSubmission.fromFirestore(doc))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quiz.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final isLastQuestion = _currentQuestionIndex == _questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quiz.title),
        actions: [
          Padding(
            padding: const EdgeInsets.all(TSizes.sm),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: TSizes.md,
                vertical: TSizes.xs,
              ),
              decoration: BoxDecoration(
                color: TColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(TSizes.md),
              ),
              child: Text(
                _formatDuration(_remainingTime),
                style: GoogleFonts.poppins(
                  color: TColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress indicator
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              backgroundColor: Colors.grey[300],
              color: TColors.primary,
              minHeight: 8,
            ),
            const SizedBox(height: TSizes.sm),
            Text(
              'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: TSizes.spaceBtwnSections),

            // Question
            Text(
              currentQuestion.question,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: TSizes.spaceBtwnSections),

            // Answer options based on question type
            if (currentQuestion.type == 'MCQ') ...[
              ...currentQuestion.options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                return RadioListTile<int>(
                  title: Text(option),
                  value: index,
                  groupValue: _userAnswers[_currentQuestionIndex] as int?,
                  onChanged: (value) {
                    setState(() {
                      _userAnswers[_currentQuestionIndex] = value;
                    });
                  },
                );
              }).toList(),
            ] else if (currentQuestion.type == 'TrueFalse') ...[
              RadioListTile<String>(
                title: const Text('True'),
                value: 'True',
                groupValue: _userAnswers[_currentQuestionIndex]?.toString(),
                onChanged: (value) {
                  setState(() {
                    _userAnswers[_currentQuestionIndex] = value;
                  });
                },
              ),
              RadioListTile<String>(
                title: const Text('False'),
                value: 'False',
                groupValue: _userAnswers[_currentQuestionIndex]?.toString(),
                onChanged: (value) {
                  setState(() {
                    _userAnswers[_currentQuestionIndex] = value;
                  });
                },
              ),
            ] else ...[ // ShortAnswer
              TextField(
                decoration: InputDecoration(
                  hintText: 'Type your answer here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(TSizes.sm),
                  ),
                ),
                onChanged: (value) {
                  _userAnswers[_currentQuestionIndex] = value;
                },
              ),
            ],
            const SizedBox(height: TSizes.spaceBtwnSections),

            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _previousQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Previous'),
                ),
                if (!isLastQuestion)
                  ElevatedButton(
                    onPressed: _nextQuestion,
                    child: const Text('Next'),
                  )
                else
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitQuiz,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColors.primary,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text('Submit Quiz'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}