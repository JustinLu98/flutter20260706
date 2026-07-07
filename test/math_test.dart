import 'package:flutter_test/flutter_test.dart';
import 'package:flutter20260706/models/game_config.dart';
import 'package:flutter20260706/models/math_question.dart';
import 'package:flutter20260706/utils/math_generator.dart';

void main() {
  group('MathGenerator Tests', () {
    test('Addition questions are within range', () {
      const config = GameConfig(
        difficulty: Difficulty.easy,
        operationType: OperationType.addition,
        gameMode: GameMode.fixedQuestions,
      );

      for (int i = 0; i < 100; i++) {
        final q = MathGenerator.generate(config);
        expect(q.operand1, greaterThanOrEqualTo(1));
        expect(q.operand1, lessThanOrEqualTo(9));
        expect(q.operand2, greaterThanOrEqualTo(1));
        expect(q.operand2, lessThanOrEqualTo(9));
        expect(q.correctAnswer, equals(q.operand1 + q.operand2));
        expect(q.questionText, equals('${q.operand1} + ${q.operand2}'));
      }
    });

    test('Subtraction results are non-negative', () {
      const config = GameConfig(
        difficulty: Difficulty.medium,
        operationType: OperationType.subtraction,
        gameMode: GameMode.fixedQuestions,
      );

      for (int i = 0; i < 100; i++) {
        final q = MathGenerator.generate(config);
        expect(q.operand1, greaterThanOrEqualTo(10));
        expect(q.operand1, lessThanOrEqualTo(99));
        expect(q.operand2, greaterThanOrEqualTo(10));
        expect(q.operand2, lessThanOrEqualTo(99));
        expect(q.operand1, greaterThanOrEqualTo(q.operand2));
        expect(q.correctAnswer, equals(q.operand1 - q.operand2));
        expect(q.questionText, equals('${q.operand1} - ${q.operand2}'));
      }
    });

    test('Division results are integers and divisor is non-zero', () {
      const config = GameConfig(
        difficulty: Difficulty.medium,
        operationType: OperationType.division,
        gameMode: GameMode.fixedQuestions,
      );

      for (int i = 0; i < 100; i++) {
        final q = MathGenerator.generate(config);
        expect(q.operand2, isNot(0));
        expect(q.operand1 % q.operand2, equals(0));
        expect(q.correctAnswer, equals(q.operand1 ~/ q.operand2));
        expect(q.questionText, equals('${q.operand1} ÷ ${q.operand2}'));
      }
    });
  });
}
