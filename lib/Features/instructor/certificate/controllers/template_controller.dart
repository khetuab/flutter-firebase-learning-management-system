import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:http_parser/http_parser.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/editable_region.dart';

class TemplateController {
  Future<String> uploadTemplate({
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
          contentType: extension.isNotEmpty
              ? MediaType('image', extension)
              : null,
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

  Future<void> updateEditableRegions({
    required String templateId,
    required List<EditableRegion> regions,
  }) async {
    await FirebaseFirestore.instance
        .collection('certificateTemplates')
        .doc(templateId)
        .update({
      'editableRegions': regions.map((e) => e.toJson()).toList(),
    });
  }
}