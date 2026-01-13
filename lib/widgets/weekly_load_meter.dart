import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WeeklyLoadMeter extends StatelessWidget {
  final int load;
  
  const WeeklyLoadMeter({super.key, required this.load});

  @override
  Widget build(BuildContext context) {
    // Determine status
    Color color;
    String label;
    Color textColor;

    if (load <= 5) {
      color = AppTheme.green500;
      label = 'Safe';
      textColor = AppTheme.green500;
    } else if (load <= 12) {
      color = AppTheme.yellow500;
      label = 'Heavy';
      textColor = AppTheme.yellow500; // Text-yellow-600 approx
    } else {
      color = AppTheme.red500;
      label = 'Overload';
      textColor = AppTheme.red500;
    }

    final maxLoad = 20;
    final percentage = min((load / maxLoad), 1.0);

    return Column(
      children: [
        SizedBox(
          width: 192,
          height: 192,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _CirclePainter(
                  color: color,
                  percentage: percentage,
                  backgroundColor: AppTheme.slate200,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$load',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CirclePainter extends CustomPainter {
  final Color color;
  final double percentage;
  final Color backgroundColor;

  _CirclePainter({
    required this.color,
    required this.percentage,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10; // Padding for stroke
    final strokeWidth = 16.0;

    // Background Circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress Arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Start from top (-90 degrees)
    final startAngle = -pi / 2;
    final sweepAngle = 2 * pi * percentage;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CirclePainter oldDelegate) {
    return oldDelegate.percentage != percentage || oldDelegate.color != color;
  }
}
