import 'package:flutter/material.dart';

class EmptyInline extends StatelessWidget {
  const EmptyInline({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(text),
      ),
    );
  }
}
