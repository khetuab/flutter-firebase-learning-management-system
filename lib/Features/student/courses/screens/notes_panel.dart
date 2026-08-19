import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../../../authentication/controllers/login/user_controller.dart';

class NotesPanel extends StatefulWidget {
  final String lessonId;
  final BuildContext parentContext;

  const NotesPanel({
    super.key,
    required this.lessonId,
    required this.parentContext,
  });

  @override
  State<NotesPanel> createState() => _NotesPanelState();
}

class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class _NotesPanelState extends State<NotesPanel> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final RxList<Note> _savedNotes = <Note>[].obs;
  final FocusNode _contentFocusNode = FocusNode();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      final notesSnapshot = await FirebaseFirestore.instance
          .collection('userNotes')
          .doc(Get.find<UserController>().userId)
          .collection('lessonNotes')
          .doc(widget.lessonId)
          .collection('notes')
          .orderBy('createdAt', descending: true)
          .get();

      _savedNotes.assignAll(notesSnapshot.docs.map((doc) {
        return Note.fromMap(doc.data()..['id'] = doc.id);
      }));
    } catch (e) {
      _showSnackbar('Error', 'Failed to load notes: $e', isError: true);
    }
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      _showSnackbar('Empty Fields', 'Please add both title and content', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final docRef = FirebaseFirestore.instance
          .collection('userNotes')
          .doc(Get.find<UserController>().userId)
          .collection('lessonNotes')
          .doc(widget.lessonId)
          .collection('notes')
          .doc();

      final note = Note(
        id: docRef.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        createdAt: DateTime.now(),
      );

      await docRef.set(note.toMap());

      if (mounted) {
        setState(() {
          _savedNotes.insert(0, note);
          _titleController.clear();
          _contentController.clear();
          _contentFocusNode.unfocus();
        });
      }

      _showSnackbar('Note Saved', 'Your note has been saved');
    } catch (e) {
      _showSnackbar('Error', 'Failed to save note: ${e.toString()}', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteNote(Note note) async {
    try {
      await FirebaseFirestore.instance
          .collection('userNotes')
          .doc(Get.find<UserController>().userId)
          .collection('lessonNotes')
          .doc(widget.lessonId)
          .collection('notes')
          .doc(note.id)
          .delete();

      _savedNotes.remove(note);
      _showSnackbar('Note Deleted', 'Your note has been removed');
    } catch (e) {
      _showSnackbar('Error', 'Failed to delete note', isError: true);
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(widget.parentContext).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(message),
          ],
        ),
        backgroundColor: isError
            ? TColors.error.withOpacity(0.8)
            : TColors.success.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(TSizes.md),
      ),
    );
  }

  void _viewFullNote(Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteDetailScreen(note: note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'My Notes',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: dark ? TColors.white : TColors.dark,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: Icon(Icons.refresh, color: TColors.primary),
              onPressed: _loadNotes,
              tooltip: 'Refresh notes',
            ),
          ],
        ),
        const SizedBox(height: TSizes.sm),

        // Note input card
        Card(
          elevation: 0,
          color: dark ? TColors.darkGrey : TColors.light,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(TSizes.md),
          ),
          child: Padding(
            padding: const EdgeInsets.all(TSizes.sm),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Note title...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: TSizes.sm,
                      vertical: TSizes.sm,
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: dark ? TColors.white : TColors.dark,
                  ),
                ),
                const Divider(height: 1),
                TextField(
                  controller: _contentController,
                  focusNode: _contentFocusNode,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Write your notes here...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: TSizes.sm,
                      vertical: TSizes.sm,
                    ),
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: dark ? TColors.white : TColors.dark,
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.only(top: TSizes.sm),
                  child: Row(
                    children: [
                      const Spacer(),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveNote,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: TSizes.lg,
                            vertical: TSizes.xs,
                          ),
                          backgroundColor: TColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          'Save Note',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: TSizes.md),

        // Notes list
        Obx(() => _savedNotes.isEmpty
            ? Center(
          child: Column(
            children: [
              Icon(
                Icons.note_add_outlined,
                size: 48,
                color: dark ? TColors.lightGrey : TColors.darkGrey,
              ),
              const SizedBox(height: TSizes.sm),
              Text(
                'No notes yet\nAdd your first note above',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: dark ? TColors.lightGrey : TColors.darkGrey,
                ),
              ),
            ],
          ),
        )
            : ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _savedNotes.length,
          separatorBuilder: (context, index) => const SizedBox(height: TSizes.sm),
          itemBuilder: (context, index) {
            final note = _savedNotes[index];
            return _buildNoteCard(note, dark);
          },
        )),
      ],
    );
  }

  Widget _buildNoteCard(Note note, bool dark) {
    return Card(
      elevation: 0,
      color: dark ? TColors.darkGrey : TColors.light,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _viewFullNote(note),
        child: Padding(
          padding: const EdgeInsets.all(TSizes.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: dark ? TColors.white : TColors.dark,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: dark ? TColors.lightGrey : TColors.darkGrey,
                    ),
                    onPressed: () => _deleteNote(note),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              Text(
                DateFormat('MMM dd, yyyy - hh:mm a').format(note.createdAt),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: dark ? TColors.lightGrey : TColors.darkGrey,
                ),
              ),
              const SizedBox(height: TSizes.xs),
              Text(
                note.content.length > 100
                    ? '${note.content.substring(0, 100)}...'
                    : note.content,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: dark ? TColors.white : TColors.dark,
                ),
              ),
              if (note.content.length > 100) ...[
                const SizedBox(height: TSizes.xs),
                Text(
                  'Tap to view full note',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                    color: TColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class NoteDetailScreen extends StatelessWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    final dark = THelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(note.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Implement edit functionality
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('MMM dd, yyyy - hh:mm a').format(note.createdAt),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: dark ? TColors.lightGrey : TColors.darkGrey,
              ),
            ),
            const SizedBox(height: TSizes.md),
            Text(
              note.content,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: dark ? TColors.white : TColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}