import 'package:flutter/material.dart';

class StageDialog extends StatefulWidget {
  const StageDialog({super.key});

  @override
  State<StageDialog> createState() => _StageDialogState();
}

class _StageDialogState extends State<StageDialog> {
  final controller = TextEditingController(text: 'Interview');

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set stage'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('This update is pushed back to the ATS.'),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Applied / Interview / Offer / Hired',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text.trim()),
          child: const Text('Update'),
        ),
      ],
    );
  }
}
