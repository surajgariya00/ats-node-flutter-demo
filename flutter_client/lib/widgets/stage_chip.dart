import 'package:flutter/material.dart';

class StageChip extends StatelessWidget {
  const StageChip({super.key, required this.stage});

  final String stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: const Color(0xFF0D5C5A).withOpacity(0.12),
      ),
      child: Text(stage, style: const TextStyle(fontSize: 12)),
    );
  }
}
