import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter20260706/models/game_record.dart';

class HistoryManager {
  static const String _keyHistory = 'math_master_history_v1';

  static Future<List<GameRecord>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_keyHistory);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList.map((item) => GameRecord.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      // Return empty in case of serialization error or version mismatch
      return [];
    }
  }

  static Future<void> saveRecord(GameRecord record) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<GameRecord> currentList = await loadHistory();
      currentList.insert(0, record); // Newest first

      final String jsonString = jsonEncode(currentList.map((e) => e.toJson()).toList());
      await prefs.setString(_keyHistory, jsonString);
    } catch (e) {
      // Ignored
    }
  }

  static Future<void> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyHistory);
    } catch (e) {
      // Ignored
    }
  }

  static Map<String, dynamic> calculateStats(List<GameRecord> records) {
    if (records.isEmpty) {
      return {
        'totalGames': 0,
        'averageAccuracy': 0.0,
        'averageSpeed': 0.0,
        'highScore': 0,
        'streak': 0,
      };
    }

    int totalGames = records.length;
    double sumAccuracy = 0;
    double sumSpeed = 0;
    int maxCorrect = 0;

    for (var r in records) {
      sumAccuracy += r.accuracy;
      sumSpeed += r.averageSpeed;
      if (r.correctAnswers > maxCorrect) {
        maxCorrect = r.correctAnswers;
      }
    }

    int streak = _calculateStreak(records);

    return {
      'totalGames': totalGames,
      'averageAccuracy': sumAccuracy / totalGames,
      'averageSpeed': sumSpeed / totalGames,
      'highScore': maxCorrect,
      'streak': streak,
    };
  }

  static int _calculateStreak(List<GameRecord> records) {
    if (records.isEmpty) return 0;

    final dates = records
        .map((r) => DateTime(r.dateTime.year, r.dateTime.month, r.dateTime.day))
        .toSet()
        .toList();
    dates.sort((a, b) => b.compareTo(a)); // Descending

    final today = DateTime.now();
    final todayMidnight = DateTime(today.year, today.month, today.day);
    final yesterdayMidnight = todayMidnight.subtract(const Duration(days: 1));

    if (dates[0] != todayMidnight && dates[0] != yesterdayMidnight) {
      return 0;
    }

    int streak = 1;
    for (int i = 0; i < dates.length - 1; i++) {
      final diff = dates[i].difference(dates[i + 1]).inDays;
      if (diff == 1) {
        streak++;
      } else if (diff > 1) {
        break; 
      }
    }
    return streak;
  }
}
