import 'package:flutter/material.dart';

/// Row showing a day and a small heat indicator (color + value).
class HeatRow extends StatelessWidget {
  final String label;
  final int load;
  final Color color;

  const HeatRow({super.key, required this.label, required this.load, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label)),
          Expanded(
            flex: 1,
            child: Container(
              height: 24,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              alignment: Alignment.center,
              child: Text('$load', style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
