import 'package:flutter/material.dart';

class NotionPageHeader extends StatelessWidget {
  final String title;
  final Widget? icon;
  final Widget? coverImage;

  const NotionPageHeader({
    super.key,
    required this.title,
    this.icon,
    this.coverImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (coverImage != null)
          SizedBox(
            height: 150,
            width: double.infinity,
            child: coverImage,
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (coverImage != null && icon != null)
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: icon,
                )
              else if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(top: 40.0),
                  child: icon,
                ),
               SizedBox(height: (coverImage != null && icon != null) ? 0 : 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),
            ],
          ),
        ),
      ],
    );
  }
}
