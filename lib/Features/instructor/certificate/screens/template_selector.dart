import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:universal_html/html.dart' as html;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http_parser/http_parser.dart';

import '../../../../utils/constants/colors.dart';
import '../models/certificate_template.dart'; // For proper MediaType

class TemplateSelector extends StatefulWidget {
  final ValueChanged<CertificateTemplate> onTemplateSelected;

  const TemplateSelector({
    super.key,
    required this.onTemplateSelected,
  });

  @override
  State<TemplateSelector> createState() => _TemplateSelectorState();
}

class _TemplateSelectorState extends State<TemplateSelector> {
  late Future<List<CertificateTemplate>> _templatesFuture;
  CertificateTemplate? _selectedTemplate;

  @override
  void initState() {
    super.initState();
    _templatesFuture = _getTemplates();
  }

  Future<List<CertificateTemplate>> _getTemplates() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('certificateTemplates')
        .get();
    return snapshot.docs
        .map((doc) => CertificateTemplate.fromJson(doc.data()))
        .toList();
  }

  Future<String> _uploadTemplate({
    Uint8List? imageBytes,
    required String fileName,
    required String title,
  }) async {
    try {
      // Cloudinary configuration
      const cloudName = 'your_cloud_name';
      const uploadPreset = 'your_upload_preset';
      const apiUrl = 'https://api.cloudinary.com/v1_1/$cloudName/upload';

      // Get file extension
      final extension = path.extension(fileName).replaceFirst('.', '');

      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(apiUrl))
        ..fields['upload_preset'] = uploadPreset
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          imageBytes!,
          filename: fileName,
          contentType: extension.isNotEmpty ? MediaType('image', extension) : null,
        ));

      // Send upload request
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseData);

      if (response.statusCode != 200) {
        throw Exception('Upload failed: ${jsonResponse['error']?.toString() ?? 'Unknown error'}');
      }

      final imageUrl = jsonResponse['secure_url'] ?? jsonResponse['url'];

      // Save template metadata to Firestore
      final doc = await FirebaseFirestore.instance
          .collection('certificateTemplates')
          .add({
        'title': title,
        'backgroundUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'editableRegions': [],
      });

      return doc.id;
    } catch (e) {
      throw Exception('Failed to upload template: $e');
    }
  }

  Future<void> _uploadNewTemplate() async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      Uint8List? imageBytes;
      String fileName = 'template_${DateTime.now().millisecondsSinceEpoch}';

      if (kIsWeb) {
        // Web implementation
        final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.click();

        await uploadInput.onChange.first;
        final file = uploadInput.files?.first;
        if (file == null) return;

        fileName = file.name;
        final reader = html.FileReader();
        reader.readAsArrayBuffer(file);
        await reader.onLoad.first;
        imageBytes = reader.result as Uint8List?;
      } else {
        // Mobile implementation
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
        if (pickedFile == null) return;

        fileName = pickedFile.name;
        imageBytes = await File(pickedFile.path).readAsBytes();
      }

      if (imageBytes == null) return;

      await _uploadTemplate(
        imageBytes: imageBytes,
        fileName: fileName,
        title: 'New Template ${DateTime.now().day}',
      );

      setState(() {
        _templatesFuture = _getTemplates();
      });

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Template uploaded successfully',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: TColors.primary,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Failed to upload: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  Widget _buildTemplateCard(CertificateTemplate template) {
    final isSelected = _selectedTemplate?.id == template.id;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedTemplate = template);
        widget.onTemplateSelected(template);
      },
      child: Card(
        elevation: isSelected ? 4 : 2,
        color: isSelected ? TColors.primary.withOpacity(0.1) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? TColors.primary : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  template.backgroundUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                template.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? TColors.primary : Colors.grey[800],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Template',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: TColors.primary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add, color: TColors.primary),
                      onPressed: _uploadNewTemplate,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<CertificateTemplate>>(
                  future: _templatesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: TColors.primary,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Text(
                        'Error loading templates',
                        style: GoogleFonts.poppins(
                          color: Colors.red[600],
                        ),
                      );
                    }

                    final templates = snapshot.data ?? [];

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: templates.length,
                      itemBuilder: (context, index) {
                        final template = templates[index];
                        return _buildTemplateCard(template);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


