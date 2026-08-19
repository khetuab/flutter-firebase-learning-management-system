import 'package:flutter/material.dart';
import 'package:learning_management_system/models/app_user.dart';

import '../../../../models/enrollment.dart';

class StudentListTile extends StatelessWidget {
  final AppUser student;
  final Enrollment enrollment;

  const StudentListTile({
    super.key,
    required this.student,
    required this.enrollment,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: student.profilePicture != null
            ? NetworkImage(student.profilePicture!)
            : null,
        child: student.profilePicture == null
            ? Text(student.fullName[0])
            : null,
      ),
      title: Text(student.fullName),
      subtitle: Text(student.email),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(
            label: Text('${(enrollment.progress * 100).round()}%'),
          ),
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () => _showMessageDialog(context, student),
          ),
        ],
      ),
    );
  }

  void _showMessageDialog(BuildContext context, AppUser student) {
    final TextEditingController _messageController = TextEditingController();
    final FocusNode _messageFocusNode = FocusNode();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  CircleAvatar(
                    backgroundImage: student.profilePicture != null
                        ? NetworkImage(student.profilePicture!)
                        : null,
                    radius: 20,
                    child: student.profilePicture == null
                        ? Text(student.fullName[0])
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Message ${student.fullName}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Send a direct message to the student:'),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _messageController,
                      focusNode: _messageFocusNode,
                      decoration: InputDecoration(
                        hintText: 'Type your message here...',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _messageController.clear();
                          },
                        ),
                      ),
                      maxLines: 5,
                      minLines: 3,
                      onChanged: (value) {
                        setState(() {}); // Rebuild to update send button state
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_messageController.text.length} characters',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _messageController.text.trim().isEmpty
                      ? null
                      : () {
                    final String message = _messageController.text.trim();
                    _sendMessageToStudent(student, message, context);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Send Message'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      _messageController.dispose();
      _messageFocusNode.dispose();
    });
  }

  void _sendMessageToStudent(AppUser student, String message, BuildContext context) {
    // Implement your actual message sending logic here
    // This could involve API calls to your backend

    print('Sending to ${student.email}: $message');

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Message sent to ${student.fullName}'),
        backgroundColor: Colors.green,
      ),
    );

    // You might want to add analytics or logging here
  }
}