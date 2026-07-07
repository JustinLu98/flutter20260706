import 'package:flutter/material.dart';
import 'package:flutter20260706/models/game_config.dart';
import 'package:flutter20260706/models/game_record.dart';
import 'package:flutter20260706/utils/history_manager.dart';
import 'package:flutter20260706/widgets/glass_container.dart';
import 'package:flutter20260706/widgets/stat_chart.dart';
import 'package:flutter20260706/screens/game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Difficulty _selectedDifficulty = Difficulty.easy;
  GameMode _selectedMode = GameMode.fixedQuestions;

  List<GameRecord> _history = [];
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final history = await HistoryManager.loadHistory();
    final stats = HistoryManager.calculateStats(history);
    setState(() {
      _history = history;
      _stats = stats;
      _isLoading = false;
    });
  }

  Future<void> _confirmClearHistory() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1B4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('清除紀錄', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('確定要清除所有練習紀錄嗎？此動作無法復原。', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('清除', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await HistoryManager.clearHistory();
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildStatsDashboard(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('練習設定'),
                        const SizedBox(height: 12),
                        _buildDifficultySelector(),
                        const SizedBox(height: 12),
                        _buildGameModeSelector(),
                        const SizedBox(height: 24),
                        _buildSectionTitle('選擇運算挑戰'),
                        const SizedBox(height: 12),
                        _buildOperationGrid(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Math Master',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '鍛鍊你的大腦，成為數學大師！',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 13,
              ),
            ),
          ],
        ),
        if (_history.isNotEmpty)
          IconButton(
            onPressed: _confirmClearHistory,
            icon: const Icon(Icons.delete_outline, color: Colors.white38, size: 24),
            tooltip: '清除歷史紀錄',
          ),
      ],
    );
  }

  Widget _buildStatsDashboard() {
    final double avgAccuracy = _stats['averageAccuracy'] as double? ?? 0.0;
    final int streak = _stats['streak'] as int? ?? 0;
    final int totalGames = _stats['totalGames'] as int? ?? 0;
    final int highScore = _stats['highScore'] as int? ?? 0;

    // Get last 7 records for line chart
    final List<double> recentAccuracies = _history.reversed
        .take(7)
        .map((r) => r.accuracy)
        .toList();

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 24,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '學習成果儀表板',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text('🔥 ', style: TextStyle(fontSize: 12)),
                      Text(
                        '$streak 天連擊',
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              StatPieChart(accuracy: avgAccuracy),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow('總練習次數', '$totalGames 次', Colors.indigoAccent),
                  const SizedBox(height: 12),
                  _buildStatRow('單場最高分', '$highScore 題', Colors.pinkAccent),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    '平均速度',
                    totalGames > 0
                        ? '${(_stats['averageSpeed'] as double).toStringAsFixed(1)} 秒/題'
                        : '0.0 秒/題',
                    Colors.amberAccent,
                  ),
                ],
              ),
            ],
          ),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Divider(color: Colors.white12, height: 1),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '最近答對率趨勢 (最多7場)',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 8),
            StatLineChart(data: recentAccuracies),
          ],
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color accentColor) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: accentColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDifficultySelector() {
    return GlassContainer(
      padding: const EdgeInsets.all(4),
      borderRadius: 16,
      child: Row(
        children: Difficulty.values.map((diff) {
          final isSelected = _selectedDifficulty == diff;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedDifficulty = diff),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  diff.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGameModeSelector() {
    return GlassContainer(
      padding: const EdgeInsets.all(4),
      borderRadius: 16,
      child: Row(
        children: GameMode.values.map((mode) {
          final isSelected = _selectedMode == mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMode = mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  mode.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOperationGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: OperationType.values.length,
      itemBuilder: (context, index) {
        final op = OperationType.values[index];
        return _buildOperationCard(op);
      },
    );
  }

  Widget _buildOperationCard(OperationType op) {
    return GestureDetector(
      onTap: () async {
        final config = GameConfig(
          difficulty: _selectedDifficulty,
          operationType: op,
          gameMode: _selectedMode,
        );
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameScreen(config: config),
          ),
        );
        _loadData();
      },
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        borderRadius: 20,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getOpBgColor(op),
                shape: BoxShape.circle,
              ),
              child: Text(
                op.icon,
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              op.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getOpSubLabel(op),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getOpBgColor(OperationType op) {
    switch (op) {
      case OperationType.addition:
        return Colors.greenAccent.withOpacity(0.1);
      case OperationType.subtraction:
        return Colors.blueAccent.withOpacity(0.1);
      case OperationType.multiplication:
        return Colors.purpleAccent.withOpacity(0.1);
      case OperationType.division:
        return Colors.amberAccent.withOpacity(0.1);
      case OperationType.mix:
        return Colors.pinkAccent.withOpacity(0.1);
    }
  }

  String _getOpSubLabel(OperationType op) {
    switch (op) {
      case OperationType.addition:
        return '迅速求和，磨練速度';
      case OperationType.subtraction:
        return '逆向精確，釐清概念';
      case OperationType.multiplication:
        return '九九乘法，挑戰極限';
      case OperationType.division:
        return '除法分配，精算商數';
      case OperationType.mix:
        return '四則混合，終極挑戰';
    }
  }
}
