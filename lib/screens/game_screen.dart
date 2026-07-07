import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter20260706/models/game_config.dart';
import 'package:flutter20260706/models/math_question.dart';
import 'package:flutter20260706/models/game_record.dart';
import 'package:flutter20260706/utils/math_generator.dart';
import 'package:flutter20260706/utils/history_manager.dart';
import 'package:flutter20260706/widgets/glass_container.dart';
import 'package:flutter20260706/widgets/numpad.dart';
import 'package:flutter20260706/screens/result_screen.dart';

class GameScreen extends StatefulWidget {
  final GameConfig config;

  const GameScreen({super.key, required this.config});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

enum FeedbackState { none, correct, incorrect }

class SineCurve extends Curve {
  final double count;
  const SineCurve({this.count = 3});

  @override
  double transformInternal(double t) {
    return sin(t * count * 2 * pi);
  }
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  final List<MathQuestion> _questions = [];
  int _currentIndex = 0;
  String _currentInput = "";
  int _score = 0;
  int _lives = 3;
  int _combo = 0;
  int _maxCombo = 0;

  // Timer states
  Timer? _timer;
  int _timerCounter = 0; // count down for TimeAttack, count up for FixedQuestions
  late DateTime _gameStartTime;
  DateTime? _questionStartTime;

  FeedbackState _feedbackState = FeedbackState.none;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _gameStartTime = DateTime.now();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: const SineCurve(count: 3),
      ),
    );

    // Initialize timer counter
    if (widget.config.gameMode == GameMode.timeAttack) {
      _timerCounter = 60;
    } else {
      _timerCounter = 0;
    }

    _startTimer();
    _nextQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isFinished) return;

      setState(() {
        if (widget.config.gameMode == GameMode.timeAttack) {
          if (_timerCounter > 0) {
            _timerCounter--;
          } else {
            _timer?.cancel();
            _finishGame();
          }
        } else {
          _timerCounter++;
        }
      });
    });
  }

  void _nextQuestion() {
    if (_isFinished) return;

    setState(() {
      final newQuestion = MathGenerator.generate(widget.config);
      _questions.add(newQuestion);
      _currentIndex = _questions.length - 1;
      _currentInput = "";
      _feedbackState = FeedbackState.none;
      _questionStartTime = DateTime.now();
    });
  }

  void _handleKeyPressed(String key) {
    if (_feedbackState != FeedbackState.none) return;
    setState(() {
      // Prevent inputting too many digits (limit to 5)
      if (_currentInput.length < 5) {
        _currentInput += key;
      }
    });
  }

  void _handleDeletePressed() {
    if (_feedbackState != FeedbackState.none) return;
    setState(() {
      if (_currentInput.isNotEmpty) {
        _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      }
    });
  }

  void _handleClearPressed() {
    if (_feedbackState != FeedbackState.none) return;
    setState(() {
      _currentInput = "";
    });
  }

  void _triggerShake() {
    _shakeController.forward(from: 0.0);
  }

  void _submitAnswer() {
    if (_currentInput.isEmpty || _feedbackState != FeedbackState.none) return;

    final currentQuestion = _questions[_currentIndex];
    currentQuestion.userAnswer = _currentInput;
    currentQuestion.timeTaken = DateTime.now().difference(_questionStartTime!);

    final isCorrect = currentQuestion.isCorrect;

    setState(() {
      if (isCorrect) {
        _feedbackState = FeedbackState.correct;
        _score++;
        _combo++;
        if (_combo > _maxCombo) {
          _maxCombo = _combo;
        }
      } else {
        _feedbackState = FeedbackState.incorrect;
        _combo = 0;
        if (widget.config.gameMode == GameMode.fixedQuestions) {
          _lives--;
        }
        _triggerShake();
      }
    });

    final delay = isCorrect ? const Duration(milliseconds: 700) : const Duration(milliseconds: 1400);

    Timer(delay, () {
      if (!mounted || _isFinished) return;

      bool shouldFinish = false;
      if (widget.config.gameMode == GameMode.fixedQuestions) {
        if (_lives <= 0 || _questions.length >= 10) {
          shouldFinish = true;
        }
      }

      if (shouldFinish) {
        _finishGame();
      } else {
        _nextQuestion();
      }
    });
  }

  Future<void> _finishGame() async {
    if (_isFinished) return;
    _isFinished = true;
    _timer?.cancel();

    // Calculate time taken
    final durationTaken = widget.config.gameMode == GameMode.timeAttack
        ? const Duration(seconds: 60)
        : Duration(seconds: _timerCounter);

    // Save record to local storage
    final record = GameRecord(
      dateTime: DateTime.now(),
      difficulty: widget.config.difficulty,
      operationType: widget.config.operationType,
      gameMode: widget.config.gameMode,
      totalQuestions: _questions.length,
      correctAnswers: _score,
      timeTaken: durationTaken,
    );

    await HistoryManager.saveRecord(record);

    if (!mounted) return;

    // Navigate to results
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          record: record,
          questions: _questions,
          maxCombo: _maxCombo,
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (_isFinished) return true;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1B4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('放棄挑戰？', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('退出後將不會儲存本次練習成績。', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('繼續練習', style: TextStyle(color: Color(0xFF818CF8))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('確定退出', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = _questions.isNotEmpty ? _questions[_currentIndex] : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _onWillPop()) {
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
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
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildProgressBar(),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Center(
                      child: currentQuestion != null
                          ? _buildQuestionCard(currentQuestion)
                          : const CircularProgressIndicator(color: Color(0xFF6366F1)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  NumPad(
                    onKeyPressed: _handleKeyPressed,
                    onDeletePressed: _handleDeletePressed,
                    onClearPressed: _handleClearPressed,
                    onSubmitPressed: _submitAnswer,
                    submitEnabled: _currentInput.isNotEmpty && _feedbackState == FeedbackState.none,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String timerText;
    if (widget.config.gameMode == GameMode.timeAttack) {
      timerText = '⏱️ $_timerCounter 秒';
    } else {
      final min = _timerCounter ~/ 60;
      final sec = _timerCounter % 60;
      timerText = '⏱️ ${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () async {
            if (await _onWillPop()) {
              if (mounted) Navigator.pop(context);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 20),
        ),
        Text(
          widget.config.operationType.label,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            timerText,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    double progress = 0.0;
    if (widget.config.gameMode == GameMode.fixedQuestions) {
      progress = _questions.length / 10.0;
    } else {
      // Time Attack progress bar decreases from 1.0 to 0.0
      progress = _timerCounter / 60.0;
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.config.gameMode == GameMode.fixedQuestions
                  ? '進度: ${_questions.length}/10 題'
                  : '得分: $_score 分',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            if (widget.config.gameMode == GameMode.fixedQuestions)
              Row(
                children: List.generate(3, (index) {
                  return Icon(
                    index < _lives ? Icons.favorite : Icons.favorite_border,
                    color: Colors.pinkAccent,
                    size: 18,
                  );
                }),
              )
            else if (_combo >= 3)
              Text(
                '🔥 連擊 $_combo！',
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 13, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: Colors.white10,
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.config.gameMode == GameMode.timeAttack
                  ? (_timerCounter < 15 ? Colors.redAccent : const Color(0xFF6366F1))
                  : const Color(0xFF10B981),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(MathQuestion question) {
    Color cardBorderColor = Colors.white.withOpacity(0.2);
    Color glowColor = Colors.transparent;

    if (_feedbackState == FeedbackState.correct) {
      cardBorderColor = Colors.greenAccent;
      glowColor = Colors.greenAccent.withOpacity(0.3);
    } else if (_feedbackState == FeedbackState.incorrect) {
      cardBorderColor = Colors.redAccent;
      glowColor = Colors.redAccent.withOpacity(0.3);
    }

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final double offset = _shakeAnimation.value * 16.0;
        return Transform.translate(
          offset: Offset(offset, 0.0),
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          boxShadow: glowColor != Colors.transparent
              ? [
                  BoxShadow(
                    color: glowColor,
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: GlassContainer(
          borderRadius: 28,
          border: Border.all(color: cardBorderColor, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                question.questionText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '=',
                style: TextStyle(color: Colors.white38, fontSize: 32),
              ),
              const SizedBox(height: 12),
              // Input display area
              Container(
                height: 70,
                width: double.infinity,
                alignment: Alignment.center,
                child: _feedbackState == FeedbackState.incorrect
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentInput.isEmpty ? '?' : _currentInput,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '正確答案是: ${question.correctAnswer}',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentInput.isEmpty ? '請輸入答案' : _currentInput,
                            style: TextStyle(
                              color: _currentInput.isEmpty
                                  ? Colors.white24
                                  : (_feedbackState == FeedbackState.correct
                                      ? Colors.greenAccent
                                      : Colors.white),
                              fontSize: _currentInput.isEmpty ? 26 : 40,
                              fontWeight: _currentInput.isEmpty ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                          if (_currentInput.isEmpty && _feedbackState == FeedbackState.none)
                            _BlinkingCursor(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        width: 3,
        height: 32,
        color: const Color(0xFF6366F1),
      ),
    );
  }
}
