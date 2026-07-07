import 'dart:math';
import 'package:flutter/material.dart';

class StatPieChart extends StatelessWidget {
  final double accuracy; // 0 to 100
  final double size;

  const StatPieChart({
    super.key,
    required this.accuracy,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PieChartPainter(
          accuracy: accuracy / 100.0,
          correctColor: const Color(0xFF10B981),
          remainingColor: Colors.white.withOpacity(0.06),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${accuracy.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '答對率',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  final double accuracy; // 0.0 to 1.0
  final Color correctColor;
  final Color remainingColor;

  _PieChartPainter({
    required this.accuracy,
    required this.correctColor,
    required this.remainingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    const strokeWidth = 8.0;

    final bgPaint = Paint()
      ..color = remainingColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    if (accuracy <= 0.0) return;

    final progressPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFF34D399),
          Color(0xFF059669),
        ],
        startAngle: -pi / 2,
        endAngle: 3 * pi / 2,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * min(accuracy, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) {
    return oldDelegate.accuracy != accuracy;
  }
}

class StatLineChart extends StatelessWidget {
  final List<double> data; // List of accuracies (e.g. [80, 90, 100])
  final double height;

  const StatLineChart({
    super.key,
    required this.data,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            '尚無足夠的歷史數據',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ),
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: CustomPaint(
        painter: _LineChartPainter(
          data: data,
          lineColor: const Color(0xFF6366F1),
          dotColor: const Color(0xFF818CF8),
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final Color dotColor;

  _LineChartPainter({
    required this.data,
    required this.lineColor,
    required this.dotColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double spacing = data.length > 1 ? size.width / (data.length - 1) : size.width;
    final double heightFactor = size.height / 100.0;

    final path = Path();
    final fillPath = Path();
    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final double x = data.length > 1 ? (i * spacing) : (size.width / 2);
      final double y = size.height - (data[i] * heightFactor);
      final offset = Offset(x, y);
      points.add(offset);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      if (i == data.length - 1) {
        fillPath.lineTo(x, size.height);
        fillPath.close();
      }
    }

    // Grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, 0), Offset(size.width, 0), gridPaint);
    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), gridPaint);
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), gridPaint);

    if (data.length > 1) {
      // Area fill
      final fillPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            lineColor.withOpacity(0.2),
            lineColor.withOpacity(0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      // Line
      final linePaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, linePaint);
    }

    // Dots
    final dotPaint = Paint()..color = dotColor;
    final dotBgPaint = Paint()..color = Colors.white;

    for (var point in points) {
      canvas.drawCircle(point, 5.0, dotBgPaint);
      canvas.drawCircle(point, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}
