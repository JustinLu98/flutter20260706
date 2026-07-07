import 'package:flutter20260706/models/game_config.dart';

class GameRecord {
  final DateTime dateTime;
  final Difficulty difficulty;
  final OperationType operationType;
  final GameMode gameMode;
  final int totalQuestions;
  final int correctAnswers;
  final Duration timeTaken;

  GameRecord({
    required this.dateTime,
    required this.difficulty,
    required this.operationType,
    required this.gameMode,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeTaken,
  });

  double get accuracy => totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0.0;
  
  // Average seconds per question
  double get averageSpeed => totalQuestions > 0 ? timeTaken.inMilliseconds / 1000 / totalQuestions : 0.0;

  Map<String, dynamic> toJson() {
    return {
      'dateTime': dateTime.toIso8601String(),
      'difficulty': difficulty.index,
      'operationType': operationType.index,
      'gameMode': gameMode.index,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'timeTakenMs': timeTaken.inMilliseconds,
    };
  }

  factory GameRecord.fromJson(Map<String, dynamic> json) {
    return GameRecord(
      dateTime: DateTime.parse(json['dateTime'] as String),
      difficulty: Difficulty.values[json['difficulty'] as int],
      operationType: OperationType.values[json['operationType'] as int],
      gameMode: GameMode.values[json['gameMode'] as int],
      totalQuestions: json['totalQuestions'] as int,
      correctAnswers: json['correctAnswers'] as int,
      timeTaken: Duration(milliseconds: json['timeTakenMs'] as int),
    );
  }
}
