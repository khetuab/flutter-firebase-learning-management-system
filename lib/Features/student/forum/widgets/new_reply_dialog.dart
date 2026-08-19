// lib/student/forum/widgets/new_reply_dialog.dart
import 'package:flutter/material.dart';

class NewReplyDialog extends StatefulWidget {
  final Function(String content) onSubmit;

  const NewReplyDialog({
    super.key,
    required this.onSubmit,
  });

  @override
  State<NewReplyDialog> createState() => _NewReplyDialogState();
}

class _NewReplyDialogState extends State<NewReplyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Reply'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _contentController,
          decoration: const InputDecoration(labelText: 'Your reply'),
          maxLines: 5,
          validator: (value) =>
          value?.isEmpty ?? true ? 'Reply cannot be empty' : null,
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
      widget.onSubmit(_contentController.text);
    }
  }
}