// lib/features/instructor/announcements/screens/create_announcement_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../controller/announcement_controller.dart';
import '../models/announcement_model.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  final Announcement? announcement;

  const CreateAnnouncementScreen({Key? key, this.announcement}) : super(key: key);

  @override
  _CreateAnnouncementScreenState createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final AnnouncementController controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DateTime? _scheduledDate;
  bool _publishNow = true;

  @override
  void initState() {
    super.initState();
    Get.find<AuthenticationRepository>().pauseRedirects();

    // If we're editing an existing announcement, populate the fields
    if (widget.announcement != null) {
      _titleController.text = widget.announcement!.title;
      _contentController.text = widget.announcement!.content;
      _publishNow = widget.announcement!.isPublished;
      _scheduledDate = widget.announcement!.scheduledAt;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    Get.find<AuthenticationRepository>().resumeRedirects();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.announcement == null ? 'Create Announcement' : 'Edit Announcement'),
        actions: [
          IconButton(
            icon: Icon(Icons.send),
            onPressed: _submitForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(TSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              SizedBox(height: TSizes.spaceBtwnInputFields),
              TextFormField(
                controller: _contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Content',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter content';
                  }
                  return null;
                },
              ),
              SizedBox(height: TSizes.spaceBtwnSections),
              SwitchListTile(
                title: Text('Publish immediately'),
                value: _publishNow,
                onChanged: (value) {
                  setState(() {
                    _publishNow = value;
                    if (value) _scheduledDate = null;
                  });
                },
              ),
              if (!_publishNow) ...[
                SizedBox(height: TSizes.spaceBtwnItems),
                ListTile(
                  title: Text('Schedule for later'),
                  subtitle: Text(_scheduledDate != null
                      ? DateFormat.yMMMd().add_jm().format(_scheduledDate!)
                      : 'Not scheduled'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: _scheduledDate ?? DateTime.now().add(Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 365)),
                    );
                    if (picked != null) {
                      final TimeOfDay? time = await showTimePicker(
                        context: context,
                        initialTime: _scheduledDate != null
                            ? TimeOfDay.fromDateTime(_scheduledDate!)
                            : TimeOfDay.now(),
                      );
                      if (time != null) {
                        setState(() {
                          _scheduledDate = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
              ],
              SizedBox(height: TSizes.spaceBtwnSections),
              Center(
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TColors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: TSizes.defaultSpace,
                      vertical: TSizes.md,
                    ),
                  ),
                  child: Text(
                    widget.announcement == null
                        ? 'Publish Announcement'
                        : 'Update Announcement',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (widget.announcement == null) {
        // Create new announcement
        controller.createAnnouncement(
          title: _titleController.text,
          content: _contentController.text,
          scheduledAt: _scheduledDate,
          publishNow: _publishNow,
        );
      } else {
        // Update existing announcement
        controller.updateAnnouncement(
          id: widget.announcement!.id,
          title: _titleController.text,
          content: _contentController.text,
          scheduledAt: _scheduledDate,
          publishNow: _publishNow,
        );
      }
    }
  }
}