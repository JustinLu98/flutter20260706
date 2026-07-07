import 'dart:math';
import 'package:flutter20260706/models/game_config.dart';
import 'package:flutter20260706/models/math_question.dart';

class MathGenerator {
  static final Random _random = Random();

  static MathQuestion generate(GameConfig config) {
    OperationType concreteOp = config.operationType;
    if (concreteOp == OperationType.mix) {
      final ops = [
        OperationType.addition,
        OperationType.subtraction,
        OperationType.multiplication,
        OperationType.division,
      ];
      concreteOp = ops[_random.nextInt(ops.length)];
    }

    int operand1 = 0;
    int operand2 = 0;
    int correctAnswer = 0;

    switch (concreteOp) {
      case OperationType.addition:
        final range = _getRangeForAddSub(config.difficulty);
        operand1 = _randomInt(range.min, range.max);
        operand2 = _randomInt(range.min, range.max);
        correctAnswer = operand1 + operand2;
        break;

      case OperationType.subtraction:
        final range = _getRangeForAddSub(config.difficulty);
        final val1 = _randomInt(range.min, range.max);
        final val2 = _randomInt(range.min, range.max);
        // Ensure non-negative result: operand1 >= operand2
        operand1 = max(val1, val2);
        operand2 = min(val1, val2);
        correctAnswer = operand1 - operand2;
        break;

      case OperationType.multiplication:
        final range = _getRangeForMul(config.difficulty);
        operand1 = _randomInt(range.min1, range.max1);
        operand2 = _randomInt(range.min2, range.max2);
        if (_random.nextBool()) {
          final temp = operand1;
          operand1 = operand2;
          operand2 = temp;
        }
        correctAnswer = operand1 * operand2;
        break;

      case OperationType.division:
        final range = _getRangeForDiv(config.difficulty);
        final divisor = _randomInt(range.minDivisor, range.maxDivisor);
        final quotient = _randomInt(range.minQuotient, range.maxQuotient);
        operand1 = divisor * quotient; // Dividend
        operand2 = divisor; // Divisor
        correctAnswer = quotient;
        break;

      case OperationType.mix:
        break;
    }

    return MathQuestion(
      operand1: operand1,
      operand2: operand2,
      operation: concreteOp,
      correctAnswer: correctAnswer,
    );
  }

  static int _randomInt(int min, int max) {
    return min + _random.nextInt(max - min + 1);
  }

  static _AddSubRange _getRangeForAddSub(Difficulty diff) {
    switch (diff) {
      case Difficulty.easy:
        return const _AddSubRange(1, 9);
      case Difficulty.medium:
        return const _AddSubRange(10, 99);
      case Difficulty.hard:
        return const _AddSubRange(100, 999);
    }
  }

  static _MulRange _getRangeForMul(Difficulty diff) {
    switch (diff) {
      case Difficulty.easy:
        return const _MulRange(1, 9, 1, 9);
      case Difficulty.medium:
        return const _MulRange(2, 19, 2, 9);
      case Difficulty.hard:
        return const _MulRange(10, 99, 2, 19);
    }
  }

  static _DivRange _getRangeForDiv(Difficulty diff) {
    switch (diff) {
      case Difficulty.easy:
        return const _DivRange(2, 9, 1, 9); // Divisor 2-9, Quotient 1-9
      case Difficulty.medium:
        return const _DivRange(2, 12, 2, 19); // Divisor 2-12, Quotient 2-19
      case Difficulty.hard:
        return const _DivRange(2, 25, 10, 50); // Divisor 2-25, Quotient 10-50
    }
  }
}

class _AddSubRange {
  final int min;
  final int max;
  const _AddSubRange(this.min, this.max);
}

class _MulRange {
  final int min1;
  final int max1;
  final int min2;
  final int max2;
  const _MulRange(this.min1, this.max1, this.min2, this.max2);
}

class _DivRange {
  final int minDivisor;
  final int maxDivisor;
  final int minQuotient;
  final int maxQuotient;
  const _DivRange(this.minDivisor, this.maxDivisor, this.minQuotient, this.maxQuotient);
}
