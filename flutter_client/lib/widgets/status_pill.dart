import 'package:flutter/material.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isOpen = status.toLowerCase() == 'open';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: isOpen
            ? Colors.green.withOpacity(0.12)
            : Colors.grey.withOpacity(0.12),
      ),
      child: Text(isOpen ? 'OPEN' : 'CLOSED',
          style: const TextStyle(fontSize: 12)),
    );
  }
}
