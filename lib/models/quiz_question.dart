// lib/models/quiz_question.dart
class QuizQuestion {
  final String id;
  final String quizId;
  final String question;
  final String type; // 'MCQ', 'TrueFalse', 'ShortAnswer'
  final List<String> options;
  final int? correctOptionIndex; // For MCQ
  final String? correctAnswer; // For TrueFalse/ShortAnswer
  final int score;

  QuizQuestion({
    required this.id,
    required this.quizId,
    required this.question,
    required this.type,
    List<String>? options,
    this.correctOptionIndex,
    this.correctAnswer,
    this.score = 1,
  }) : options = options ?? (type == 'MCQ' ? ['', '', '', ''] : []);

  factory QuizQuestion.fromMap(String id, Map<String, dynamic> data) => QuizQuestion(
    id: id,
    quizId: data['quizId'],
    question: data['question'],
    type: data['type'],
    options: data['type'] == 'MCQ'
        ? List<String>.from(data['options'])
        : [],
    correctOptionIndex: data['correctOptionIndex'],
    correctAnswer: data['correctAnswer'],
    score: data['score'] ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'quizId': quizId,
    'question': question,
    'type': type,
    if (type == 'MCQ') 'options': options,
    if (type == 'MCQ') 'correctOptionIndex': correctOptionIndex,
    if (type != 'MCQ') 'correctAnswer': correctAnswer,
    'score': score,
  };

  QuizQuestion copyWith({
    String? id,
    String? quizId,
    String? question,
    String? type,
    List<String>? options,
    int? correctOptionIndex,
    String? correctAnswer,
    int? score,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      question: question ?? this.question,
      type: type ?? this.type,
      options: options ?? List.from(this.options),
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      score: score ?? this.score,
    );
  }
}