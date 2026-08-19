import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learning_management_system/Features/instructor/certificate/screens/template_selector.dart';
import '../../../../utils/constants/colors.dart';
import '../../course/controllers/course_controller.dart';
import '../../dashboard/widgets/teacher_sidebar.dart';
import '../controllers/certificate_controller.dart';
import '../models/certificate_criteria.dart';
import '../models/certificate_recipient.dart';
import '../models/certificate_template.dart';
import '../widgets/certificate_preview.dart';
import '../widgets/settings_form.dart';
import '../widgets/signiture_canvas.dart';

class CertificateGeneratorScreen extends StatefulWidget {
  const CertificateGeneratorScreen({super.key});

  @override
  State<CertificateGeneratorScreen> createState() =>
      _CertificateGeneratorScreenState();
}

class _CertificateGeneratorScreenState
    extends State<CertificateGeneratorScreen> {
  final CertificateController _certificateController = CertificateController();
  final CourseController courseController = Get.put(CourseController());
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _studentNameController = TextEditingController();
  final TextEditingController _courseNameController = TextEditingController();
  final TextEditingController _scoreController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Uint8List? _signatureImage;

  CertificateTemplate? _selectedTemplate;
  CertificateCriteria _criteria = CertificateCriteria();

  @override
  void initState() {
    super.initState();
    // Initialize with course data if available
    if (courseController.selectedCourse.value != null) {
      _courseNameController.text = courseController.selectedCourse.value!.title;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _studentNameController.dispose();
    _courseNameController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final maxPreviewWidth = isMobile
        ? MediaQuery.of(context).size.width * 0.9
        : 300.0;

    return Scaffold(
      backgroundColor: Colors.white,
      key: _scaffoldKey,
      drawer: isMobile ? TeacherSidebar(user: courseController.appUser.value!) : null,
      appBar: AppBar(
        title: Text(
          'Certificate Generator',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: TColors.white,
          ),
        ),
        backgroundColor: TColors.primary,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: TColors.white),
        leading: isMobile
            ? IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        )
            : null,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile)
            SizedBox(
              width: 250,
              child: TeacherSidebar(user: courseController.appUser.value!),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 2,
                    color: TColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: TColors.primary.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Template',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: TColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TemplateSelector(
                            onTemplateSelected: (template) {
                              setState(() => _selectedTemplate = template as CertificateTemplate?);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_selectedTemplate != null) ...[
                    Card(
                      elevation: 2,
                      color: TColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: TColors.primary.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            if (isMobile) ...[
                              SizedBox(
                                width: maxPreviewWidth,
                                child: CertificatePreview(
                                  template: _selectedTemplate!,
                                  recipient: _createRecipient(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildRecipientForm(),
                              const SizedBox(height: 16),
                              SettingsForm(
                                criteria: _criteria,
                                onChanged: (newCriteria) => setState(
                                      () => _criteria = newCriteria,
                                ),
                              ),
                            ] else ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: maxPreviewWidth,
                                    child: CertificatePreview(
                                      template: _selectedTemplate!,
                                      recipient: _createRecipient(),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        _buildRecipientForm(),
                                        const SizedBox(height: 16),
                                        SettingsForm(
                                          criteria: _criteria,
                                          onChanged: (newCriteria) => setState(
                                                () => _criteria = newCriteria,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                            TextField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                labelText: 'Recipient Email',
                                labelStyle: GoogleFonts.poppins(
                                  color: TColors.primary.withOpacity(0.8),
                                ),
                                filled: true,
                                fillColor: TColors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: TColors.primary.withOpacity(0.3),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: TColors.primary,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Signature',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: TColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 200,
                              decoration: BoxDecoration(
                                color: TColors.white,
                                border: Border.all(
                                  color: TColors.primary.withOpacity(0.3),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SignatureCanvas(
                                  onSigned: (signature) {
                                    setState(() {
                                      _signatureImage = signature;
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _generateCertificate,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: TColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 2,
                                ),
                                child: Text(
                                  'Generate Certificate',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: TColors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recipient Details',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: TColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _studentNameController,
          decoration: InputDecoration(
            labelText: 'Student Name',
            labelStyle: GoogleFonts.poppins(
              color: TColors.primary.withOpacity(0.8),
            ),
            filled: true,
            fillColor: TColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: TColors.primary.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: TColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _courseNameController,
          decoration: InputDecoration(
            labelText: 'Course Name',
            labelStyle: GoogleFonts.poppins(
              color: TColors.primary.withOpacity(0.8),
            ),
            filled: true,
            fillColor: TColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: TColors.primary.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: TColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _scoreController,
          decoration: InputDecoration(
            labelText: 'Score (optional)',
            labelStyle: GoogleFonts.poppins(
              color: TColors.primary.withOpacity(0.8),
            ),
            filled: true,
            fillColor: TColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: TColors.primary.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: TColors.primary,
                width: 1.5,
              ),
            ),
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  CertificateRecipient _createRecipient() {
    return CertificateRecipient(
      studentId: 'generated_${DateTime.now().millisecondsSinceEpoch}',
      studentName: _studentNameController.text.isNotEmpty
          ? _studentNameController.text
          : 'Student Name',
      courseId: courseController.selectedCourse.value?.id ?? 'course_id',
      courseName: _courseNameController.text.isNotEmpty
          ? _courseNameController.text
          : 'Course Name',
      score: _scoreController.text.isNotEmpty
          ? double.tryParse(_scoreController.text)
          : null,
    );
  }

  void _generateCertificate() async {
    if (_selectedTemplate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a template first'),
          backgroundColor: TColors.primary,
        ),
      );
      return;
    }

    if (_studentNameController.text.isEmpty || _courseNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all required fields'),
          backgroundColor: TColors.primary,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: CircularProgressIndicator(
          color: TColors.primary,
        ),
      ),
    );

    try {
      final recipient = _createRecipient();

      await _certificateController.generateAndDeliverCertificate(
        templateId: _selectedTemplate!.id,
        recipient: recipient,
        recipientEmail: _emailController.text,
        customMessage: _criteria.defaultMessage,
        signatureImage: _signatureImage,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Certificate sent successfully!'),
            backgroundColor: TColors.primary,
          ),
        );

        // Clear form after successful generation
        setState(() {
          _studentNameController.clear();
          _emailController.clear();
          _signatureImage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}