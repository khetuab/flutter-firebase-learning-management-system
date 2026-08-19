// lib/student/forum/widgets/new_thread_dialog.dart
import 'package:flutter/material.dart';

class NewThreadDialog extends StatefulWidget {
  final String courseId;
  final Function(String title, String content, bool isQuestion) onSubmit;

  const NewThreadDialog({
    super.key,
    required this.courseId,
    required this.onSubmit,
  });

  @override
  State<NewThreadDialog> createState() => _NewThreadDialogState();
}

class _NewThreadDialogState extends State<NewThreadDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isQuestion = true;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Thread'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                value?.isEmpty ?? true ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(labelText: 'Content'),
                maxLines: 5,
                validator: (value) =>
                value?.isEmpty ?? true ? 'Content is required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _isQuestion,
                    onChanged: (value) => setState(() => _isQuestion = value ?? true),
                  ),
                  const Text('This is a question'),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitForm,
          child: const Text('Post'),
        ),
      ],
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSubmit(
        _titleController.text,
        _contentController.text,
        _isQuestion,
      );
    }
  }
}