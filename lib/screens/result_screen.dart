import 'package:flutter/material.dart';
import 'package:flutter20260706/models/game_config.dart';
import 'package:flutter20260706/models/game_record.dart';
import 'package:flutter20260706/models/math_question.dart';
import 'package:flutter20260706/widgets/glass_container.dart';
import 'package:flutter20260706/screens/game_screen.dart';

class ResultScreen extends StatelessWidget {
  final GameRecord record;
  final List<MathQuestion> questions;
  final int maxCombo;

  const ResultScreen({
    super.key,
    required this.record,
    required this.questions,
    required this.maxCombo,
  });

  String _getGrade() {
    final acc = record.accuracy;
    if (acc >= 100) return 'S';
    if (acc >= 90) return 'A';
    if (acc >= 80) return 'B';
    if (acc >= 60) return 'C';
    return 'D';
  }

  String _getGradeText(String grade) {
    switch (grade) {
      case 'S':
        return '完美無瑕！你就是數學之神！';
      case 'A':
        return '出神入化！運算與速度兼備！';
      case 'B':
        return '做得好！再接再厲挑戰極限！';
      case 'C':
        return '不錯喔！多練習能更上層樓！';
      default:
        return '加油！持續練習會大幅進步！';
    }
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'S':
        return Colors.amberAccent;
      case 'A':
        return Colors.greenAccent;
      case 'B':
        return Colors.blueAccent;
      case 'C':
        return Colors.orangeAccent;
      default:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grade = _getGrade();
    final gradeColor = _getGradeColor(grade);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0B0914),
              Color(0xFF130E26),
              Color(0xFF1A1235),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  '練習成果',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _buildGradeCard(grade, gradeColor),
                const SizedBox(height: 16),
                _buildStatsGrid(),
                const SizedBox(height: 20),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '題目檢視與分析',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _buildReviewList(),
                ),
                const SizedBox(height: 16),
                _buildActionButtons(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradeCard(String grade, Color color) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Row(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 15,
                  spreadRadius: 1,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              grade,
              style: TextStyle(
                color: color,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGradeText(grade),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '難度: ${record.difficulty.label} • 模式: ${record.gameMode.label}',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    final speed = record.averageSpeed;
    final timeStr = record.gameMode == GameMode.timeAttack
        ? '60秒挑戰'
        : '${record.timeTaken.inSeconds} 秒';

    return Row(
      children: [
        Expanded(child: _buildStatItem('答對題數', '${record.correctAnswers}/${record.totalQuestions}', const Color(0xFF10B981))),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem('正確率', '${record.accuracy.toStringAsFixed(0)}%', const Color(0xFF3B82F6))),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem('最高連擊', '$maxCombo 回', Colors.orangeAccent)),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      borderRadius: 16,
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewList() {
    if (questions.isEmpty) {
      return const Center(child: Text('無題目紀錄', style: TextStyle(color: Colors.white38)));
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: questions.length,
      itemBuilder: (context, index) {
        final q = questions[index];
        final isCorrect = q.isCorrect;
        final questionTime = q.timeTaken?.inMilliseconds != null
            ? '${(q.timeTaken!.inMilliseconds / 1000).toStringAsFixed(1)}秒'
            : '-';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            borderRadius: 16,
            color: isCorrect ? Colors.greenAccent : Colors.redAccent,
            opacity: 0.04,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                  child: Icon(
                    isCorrect ? Icons.check : Icons.close,
                    color: isCorrect ? Colors.greenAccent : Colors.redAccent,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${q.operand1} ${q.operation == OperationType.multiplication ? '×' : q.operation == OperationType.division ? '÷' : q.operation == OperationType.addition ? '+' : '-'} ${q.operand2} = ${q.correctAnswer}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '你的答案: ${q.userAnswer.isEmpty ? '無' : q.userAnswer}',
                            style: TextStyle(
                              color: isCorrect ? Colors.white60 : Colors.redAccent.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '⏱️ $questionTime',
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withOpacity(0.2)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              '回主畫面',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => GameScreen(
                    config: GameConfig(
                      difficulty: record.difficulty,
                      operationType: record.operationType,
                      gameMode: record.gameMode,
                    ),
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                '再玩一次',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
