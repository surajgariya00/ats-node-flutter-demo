import 'package:flutter/material.dart';

class NewJobPayload {
  final String title;
  final String department;
  final String location;

  const NewJobPayload(this.title, this.department, this.location);
}

class NewJobDialog extends StatefulWidget {
  const NewJobDialog({super.key});

  @override
  State<NewJobDialog> createState() => _NewJobDialogState();
}

class _NewJobDialogState extends State<NewJobDialog> {
  final title = TextEditingController(text: 'Growth Marketing Lead');
  final dept = TextEditingController(text: 'Marketing');
  final location = TextEditingController(text: 'Bengaluru');

  @override
  void dispose() {
    title.dispose();
    dept.dispose();
    location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Post Job (Demo)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Create a new role and push it into the connected ATS.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: dept,
            decoration: const InputDecoration(labelText: 'Department'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: location,
            decoration: const InputDecoration(labelText: 'Location'),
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
              NewJobPayload(
                title.text.trim(),
                dept.text.trim(),
                location.text.trim(),
              ),
            );
          },
          child: const Text('Post'),
        ),
      ],
    );
  }
}
