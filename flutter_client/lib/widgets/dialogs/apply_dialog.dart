import 'package:flutter/material.dart';

class ApplyPayload {
  final String name;
  final String email;

  const ApplyPayload(this.name, this.email);
}

class ApplyDialog extends StatefulWidget {
  const ApplyDialog({super.key, required this.jobTitle});

  final String jobTitle;

  @override
  State<ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<ApplyDialog> {
  final name = TextEditingController(text: 'Riya Kapoor');
  final email = TextEditingController(text: 'riya.kapoor@example.com');

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Apply to "${widget.jobTitle}"'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Creates a candidate and application record inside the ATS.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              ApplyPayload(name.text.trim(), email.text.trim()),
            );
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
