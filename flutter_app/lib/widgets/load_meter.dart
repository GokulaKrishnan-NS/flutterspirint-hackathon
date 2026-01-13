import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'dart:math' as math;

class LoadMeter extends StatelessWidget {
  final LoadLevel level;
  final int percentage;

  const LoadMeter({
    super.key,
    required this.level,
    required this.percentage,
  });

  Color getColor() {
    switch (level) {
      case LoadLevel.safe:
        return const Color(0xFF10B981);
      case LoadLevel.heavy:
        return const Color(0xFFF59E0B);
      case LoadLevel.overload:
        return const Color(0xFFEF4444);
    }
  }

  String getLabel() {
    switch (level) {
      case LoadLevel.safe:
        return 'Safe';
      case LoadLevel.heavy:
        return 'Heavy';
      case LoadLevel.overload:
        return 'Overload';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 192, // w-48 ~ 12rem * 16 = 192
          height: 192,
          child: Stack(
            children: [
              // Background circle
              Center(
                child: SizedBox(
                  width: 140, // r=70 -> d=140
                  height: 140,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 12,
                    color: Colors.grey[200], // stroke="#e5e7eb"
                  ),
                ),
              ),
              // Progress circle
              Center(
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: Transform.rotate(
                    angle: -math.pi / 2, // -rotate-90
                    child: CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 12,
                      color: getColor(),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 36, // text-4xl
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      getLabel(),
                      style: const TextStyle(
                        fontSize: 14, // text-sm
                        color: Color(0xFF717182),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
