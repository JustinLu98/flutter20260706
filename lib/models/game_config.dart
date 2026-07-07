enum Difficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case Difficulty.easy:
        return '簡單 (個位數)';
      case Difficulty.medium:
        return '中等 (雙位數)';
      case Difficulty.hard:
        return '困難 (三位數)';
    }
  }
}

enum OperationType {
  addition,
  subtraction,
  multiplication,
  division,
  mix;

  String get label {
    switch (this) {
      case OperationType.addition:
        return '加法';
      case OperationType.subtraction:
        return '減法';
      case OperationType.multiplication:
        return '乘法';
      case OperationType.division:
        return '除法';
      case OperationType.mix:
        return '混合挑戰';
    }
  }

  String get icon {
    switch (this) {
      case OperationType.addition:
        return '➕';
      case OperationType.subtraction:
        return '➖';
      case OperationType.multiplication:
        return '✖️';
      case OperationType.division:
        return '➗';
      case OperationType.mix:
        return '🔀';
    }
  }
}

enum GameMode {
  timeAttack,
  fixedQuestions;

  String get label {
    switch (this) {
      case GameMode.timeAttack:
        return '限時挑戰 (60秒)';
      case GameMode.fixedQuestions:
        return '固定題數 (10題)';
    }
  }
}

class GameConfig {
  final Difficulty difficulty;
  final OperationType operationType;
  final GameMode gameMode;

  const GameConfig({
    required this.difficulty,
    required this.operationType,
    required this.gameMode,
  });
}
