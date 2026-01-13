import 'package:flutter/material.dart';

enum NotionBlockType { text, h1, h2, h3, callout, task }

class NotionBlock extends StatelessWidget {
  final Widget child;
  final NotionBlockType type;
  final VoidCallback? onTap;

  const NotionBlock({
    super.key,
    required this.child,
    this.type = NotionBlockType.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      hoverColor: Colors.grey.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
        child: child,
      ),
    );
  }
}

class NotionHeaderBlock extends StatelessWidget {
  final String text;
  final int level;

  const NotionHeaderBlock({super.key, required this.text, this.level = 1});

  @override
  Widget build(BuildContext context) {
    double fontSize;
    FontWeight fontWeight;
    double topPadding;

    switch (level) {
      case 1:
        fontSize = 30;
        fontWeight = FontWeight.w700;
        topPadding = 24;
        break;
      case 2:
        fontSize = 24;
        fontWeight = FontWeight.w600;
        topPadding = 18;
        break;
      case 3:
        fontSize = 20;
        fontWeight = FontWeight.w600;
        topPadding = 12;
        break;
      default:
        fontSize = 16;
        fontWeight = FontWeight.w600;
        topPadding = 8;
    }

    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: 4),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, fontWeight: fontWeight),
      ),
    );
  }
}

class NotionCalloutBlock extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const NotionCalloutBlock({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.grey[100],
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Colors.black),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
