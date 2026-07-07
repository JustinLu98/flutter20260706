import 'package:flutter20260706/models/game_config.dart';

class MathQuestion {
  final int operand1;
  final int operand2;
  final OperationType operation;
  final int correctAnswer;
  String userAnswer;
  Duration? timeTaken;

  MathQuestion({
    required this.operand1,
    required this.operand2,
    required this.operation,
    required this.correctAnswer,
    this.userAnswer = '',
    this.timeTaken,
  });

  bool get isAnswered => userAnswer.isNotEmpty;
  bool get isCorrect => isAnswered && int.tryParse(userAnswer) == correctAnswer;

  String get questionText {
    switch (operation) {
      case OperationType.addition:
        return '$operand1 + $operand2';
      case OperationType.subtraction:
        return '$operand1 - $operand2';
      case OperationType.multiplication:
        return '$operand1 × $operand2';
      case OperationType.division:
        return '$operand1 ÷ $operand2';
      case OperationType.mix:
        return '$operand1 ? $operand2'; // mix should resolve to concrete op
    }
  }

  MathQuestion copyWith({
    String? userAnswer,
    Duration? timeTaken,
  }) {
    return MathQuestion(
      operand1: operand1,
      operand2: operand2,
      operation: operation,
      correctAnswer: correctAnswer,
      userAnswer: userAnswer ?? this.userAnswer,
      timeTaken: timeTaken ?? this.timeTaken,
    );
  }
}
