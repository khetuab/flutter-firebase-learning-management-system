import 'dart:developer' as developer;
import 'dart:typed_data';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:qr_flutter/qr_flutter.dart' if (dart.library.html) 'dart:html' as web;
import 'package:pdf/widgets.dart' as pw;
import 'dart:js' as js;
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart'; // for Rect

import 'dart:io' as io show File;
import 'dart:html' as html;
import 'package:qr_flutter/qr_flutter.dart';

// Models
import '../models/certificate_recipient.dart';
import '../models/certificate_template.dart';
import '../models/editable_region.dart';

class CertificateController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _logTag = 'CertificateController';
  // Cloudinary Configuration
  static const String _cloudName = 'deygdefma';
  static const String _uploadPreset = 'unsigned_uploads';
  static const String _cloudinaryUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/upload';

  Future<void> generateAndDeliverCertificate({
    required String templateId,
    required CertificateRecipient recipient,
    required String recipientEmail,
    String? customMessage,
    Uint8List? signatureImage,
  }) async {
    developer.log('Starting certificate generation', name: _logTag);
    try {
      developer.log('Fetching template: $templateId', name: _logTag);
      final template = await getTemplate(templateId);

      developer.log('Generating verification code', name: _logTag);
      final verificationCode = _generateVerificationCode();
      developer.log('Generated code: $verificationCode', name: _logTag);

      developer.log('Generating PDF', name: _logTag);
      final pdfBytes = await _generatePdf(
        template: template,
        recipient: recipient,
        customMessage: customMessage,
        signatureImage: signatureImage,
        verificationCode: verificationCode,
      );
      developer.log('PDF generated (${pdfBytes.length} bytes)', name: _logTag);

      developer.log('Uploading PDF to Cloudinary', name: _logTag);
      final pdfUrl = await _uploadPdf(
        pdfBytes,
        'certificates/${recipient.studentId}_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      developer.log('PDF uploaded to: $pdfUrl', name: _logTag);

      developer.log('Generating QR code', name: _logTag);
      final qrCodeUrl = await _generateAndUploadQrCode(verificationCode);
      developer.log('QR code generated at: $qrCodeUrl', name: _logTag);

      developer.log('Saving certificate record to Firestore', name: _logTag);
      await _saveCertificateRecord(
        recipient: recipient,
        pdfUrl: pdfUrl,
        qrCodeUrl: qrCodeUrl,
        verificationCode: verificationCode,
      );
      developer.log('Certificate record saved', name: _logTag);

      developer.log('Sending notification email', name: _logTag);
      await _sendNotification(
        recipientEmail: recipientEmail,
        recipientName: recipient.studentName,
        certificateUrl: pdfUrl,
        verificationCode: verificationCode,
      );
      developer.log('Notification sent', name: _logTag);

      developer.log('Certificate generation completed successfully', name: _logTag);
    } catch (e, stackTrace) {
      developer.log('Certificate generation failed',
          name: _logTag,
          error: e,
          stackTrace: stackTrace
      );
      throw Exception('Certificate generation failed: $e');
    }
  }

  Future<List<CertificateTemplate>> getTemplates() async {
    try {
      final querySnapshot = await _firestore
          .collection('certificateTemplates')
          .get();

      return querySnapshot.docs
          .map((doc) {
        final data = doc.data();
        return CertificateTemplate.fromJson({
          ...data,
          'id': doc.id, // 🔥 Inject the real document ID here
        });
      })
          .toList();

    } catch (e) {
      throw Exception('Failed to fetch templates: $e');
    }
  }

  Future<CertificateTemplate> getTemplate(String templateId) async {
    developer.log('Fetching template $templateId', name: _logTag);
    try {
      final doc = await _firestore
          .collection('certificateTemplates')
          .doc(templateId)
          .get();

      if (!doc.exists) {
        final message = 'Template not found in Firestore: $templateId';
        developer.log(message, name: _logTag);
        throw Exception(message); // ← Throw instead of returning fallback
      }

      final data = doc.data();
      if (data == null || !(data.containsKey('backgroundUrl'))) {
        final message = 'Template missing backgroundUrl or invalid: $templateId';
        developer.log(message, name: _logTag);
        throw Exception(message); // ← Ensures proper template structure
      }

      developer.log('Template loaded successfully: ${data['title']}', name: _logTag);
      return CertificateTemplate.fromJson(data);
    } catch (e, stackTrace) {
      developer.log('Failed to fetch template',
          name: _logTag,
          error: e,
          stackTrace: stackTrace);
      throw Exception('Template fetch failed: $e'); // ← Don't use fallback silently
    }
  }


  CertificateTemplate _createDefaultTemplate(String templateId) {
    return CertificateTemplate(
      id: templateId,
      title: 'Default Template',
      backgroundUrl: 'https://i.postimg.cc/CLFQfbjM/pngtree-red-and-gold-frame-certificate-background-border-vector-image-16826459.jpg',
      defaultMessage: 'Certificate of Completion',
      editableRegions: [
        EditableRegion(
          id: 'main_message',
          type: 'text',
          bounds: Rect.fromLTWH(50, 150, 500, 100),
          defaultText: 'This certifies that [Name] has completed [Course]',
        ),
      ],
    );
  }

// Get all templates
  Future<List<CertificateTemplate>> getAllTemplates() async {
    try {
      final querySnapshot = await _firestore
          .collection('certificateTemplates')
          .get();

      return querySnapshot.docs
          .map((doc) {
        final data = doc.data();
        return CertificateTemplate.fromJson({
          ...data,
          'id': doc.id,
        });
      })
          .toList();

    } catch (e) {
      throw Exception('Failed to fetch templates: $e');
    }
  }
  String _generateVerificationCode() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    return 'CERT-${random.substring(random.length - 8)}';
  }

  Future<Uint8List> _generatePdf({
    required CertificateTemplate template,
    required CertificateRecipient recipient,
    required String verificationCode,
    String? customMessage,
    Uint8List? signatureImage,
  }) async {
    developer.log('Starting PDF generation', name: _logTag);
    try {
      final pdf = pw.Document();

      // Process images
      final processedSignature = await _processSignatureImage(signatureImage);
      final bgImage = pw.MemoryImage(await _loadNetworkImage(template.backgroundUrl));
      final qrCodeUrl = await _generateQrCodeImage(verificationCode);
      final qrImageBytes = await _loadNetworkImage(qrCodeUrl);
      final qrImage = pw.MemoryImage(qrImageBytes);
      final signature = processedSignature.isNotEmpty
          ? pw.MemoryImage(processedSignature)
          : null;

      // Prepare certificate text
      final message = (customMessage ?? template.defaultMessage ?? 'Certificate of Completion')
          .replaceAll('[Name]', recipient.studentName)
          .replaceAll('[Course]', recipient.courseName)
          .replaceAll('[Score]', recipient.score?.toString() ?? 'N/A')
          .replaceAll('[Date]', _formatDate(DateTime.now()));

      // Modern certificate design
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Stack(
              children: [
                // Background image with overlay
                pw.Container(
                  decoration: pw.BoxDecoration(
                    image: pw.DecorationImage(
                      image: bgImage,
                      fit: pw.BoxFit.cover,
                    ),
                    color: PdfColors.grey,
                  ),
                ),

                // Main content container
                pw.Container(
                  padding: pw.EdgeInsets.all(40),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      // Header
                      pw.Text('CERTIFICATE OF ACHIEVEMENT',
                          style: pw.TextStyle(
                            fontSize: 28,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800,
                          )),
                      pw.SizedBox(height: 20),

                      // Decorative element
                      pw.Container(
                        height: 3,
                        width: 150,
                        color: PdfColors.blue800,
                      ),
                      pw.SizedBox(height: 30),

                      // Main message
                      pw.Text('This certifies that',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontStyle: pw.FontStyle.italic,
                          )),
                      pw.SizedBox(height: 20),

                      // Recipient name
                      pw.Text(recipient.studentName,
                          style: pw.TextStyle(
                            fontSize: 32,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          )),
                      pw.SizedBox(height: 20),

                      // Course completion text
                      pw.Text('has successfully completed the course',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontStyle: pw.FontStyle.italic,
                          )),
                      pw.SizedBox(height: 20),

                      // Course name
                      pw.Text(recipient.courseName,
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          )),
                      pw.SizedBox(height: 30),

                      // Custom message
                      pw.Text(message,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 16,
                          )),
                      pw.SizedBox(height: 40),

                      // Signature and date row
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          // Signature
                          if (signature != null)
                            pw.Column(
                              children: [
                                pw.Image(signature, width: 150),
                                pw.Container(
                                  width: 150,
                                  height: 1,
                                  color: PdfColors.black,
                                ),
                                pw.Text('Authorized Signature',
                                    style: pw.TextStyle(
                                      fontSize: 12,
                                    )),
                              ],
                            ),

                          // Date
                          pw.Column(
                            children: [
                              pw.Text(_formatDate(DateTime.now()),
                                  style: pw.TextStyle(
                                    fontSize: 14,
                                    fontWeight: pw.FontWeight.bold,
                                  )),
                              pw.Container(
                                width: 100,
                                height: 1,
                                color: PdfColors.black,
                              ),
                              pw.Text('Date',
                                  style: pw.TextStyle(
                                    fontSize: 12,
                                  )),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // QR code positioned in corner
                pw.Positioned(
                  right: 30,
                  bottom: 30,
                  child: pw.Container(
                    width: 80,
                    height: 80,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColors.blue800,
                        width: 1,
                      ),
                    ),
                    child: pw.Image(qrImage),
                  ),
                ),

                // Certificate number
                pw.Positioned(
                  left: 30,
                  bottom: 30,
                  child: pw.Text('Certificate ID: $verificationCode',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey600,
                      )),
                ),
              ],
            );
          },
        ),
      );

      return pdf.save();
    } catch (e, stackTrace) {
      developer.log('PDF generation failed',
          name: _logTag,
          error: e,
          stackTrace: stackTrace
      );
      rethrow;
    }
  }

  Future<String> _generateQrCodeImage(String data) async {
    developer.log('Generating QR code for: $data', name: _logTag);
    try {
      if (kIsWeb) {
        developer.log('Using fallback QR generation for web', name: _logTag);
        return _generateFallbackQrCode(data);
      } else {
        // Mobile implementation
        final qrImage = await QrPainter(
          data: data,
          version: QrVersions.auto,
          gapless: true,
        ).toImageData(300);
        return await _uploadImage(
          qrImage!.buffer.asUint8List(),
          'qrcodes/${DateTime.now().millisecondsSinceEpoch}.png',
        );
      }
    } catch (e, stackTrace) {
      developer.log('QR code generation failed',
          name: _logTag,
          error: e,
          stackTrace: stackTrace
      );
      throw Exception('QR code generation failed: $e');
    }
  }


  Future<String> _generateAndUploadQrCode(String data) async {
    try {
      if (kIsWeb) {
        // First try the proper QR generation
        try {
          final qrDataUrl = await _generateQrCodeImage(data);
          if (qrDataUrl.startsWith('data:image')) {
            return qrDataUrl;
          }
        } catch (e) {
          developer.log('Primary QR generation failed, using fallback',
              name: _logTag, error: e);
        }

        // Fallback to simple text-based QR
        return _generateFallbackQrCode(data);
      } else {
        final qrBytes = await _generateQrCodeMobile(data);
        return await _uploadImage(
          qrBytes,
          'qrcodes/${DateTime.now().millisecondsSinceEpoch}.png',
        );
      }
    } catch (e) {
      throw Exception('QR code generation failed: $e');
    }
  }

  String _generateFallbackQrCode(String data) {
    // Simple fallback that just returns a URL with the code as parameter
    return 'https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=$data';
  }

  Future<Uint8List> _generateQrCodeMobile(String data) async {
    try {
      final painter = QrPainter(
        data: data,
        version: QrVersions.auto,
        gapless: true,
      );
      final picData = await painter.toImageData(300);
      return picData!.buffer.asUint8List();
    } catch (e) {
      throw Exception('Mobile QR generation failed: $e');
    }
  }

  Future<Uint8List> _processSignatureImage(Uint8List? image) async {
    if (image == null || image.isEmpty) return Uint8List(0);

    try {
      final decoded = img.decodeImage(image);
      if (decoded == null) throw Exception('Invalid image');
      final resized = img.copyResize(decoded, width: 200);
      return Uint8List.fromList(img.encodePng(resized));
    } catch (e) {
      throw Exception('Signature processing failed: $e');
    }
  }

  Future<String> _uploadPdf(Uint8List pdfBytes, String fileName) async {
    return _uploadFile(pdfBytes, fileName, 'raw');
  }

  Future<String> _uploadImage(Uint8List imageBytes, String fileName) async {
    return _uploadFile(imageBytes, fileName, 'image');
  }

  Future<String> _uploadFile(Uint8List bytes, String fileName, String type) async {
    developer.log('Uploading file $fileName ($type)', name: _logTag);
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_cloudinaryUrl))
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

      developer.log('Sending upload request', name: _logTag);
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseData);

      if (response.statusCode != 200) {
        developer.log('Upload failed with status ${response.statusCode}: $jsonResponse',
            name: _logTag);
        throw Exception('Upload failed: ${jsonResponse['error']?.toString() ?? 'Unknown error'}');
      }

      final url = jsonResponse['secure_url'] ?? jsonResponse['url'];
      developer.log('File uploaded successfully to: $url', name: _logTag);
      return url;
    } catch (e, stackTrace) {
      developer.log('File upload failed',
          name: _logTag,
          error: e,
          stackTrace: stackTrace
      );
      throw Exception('Upload failed: $e');
    }
  }

  Future<void> _saveCertificateRecord({
    required CertificateRecipient recipient,
    required String pdfUrl,
    required String qrCodeUrl,
    required String verificationCode,
  }) async {
    await _firestore.collection('certificates').add({
      'studentId': recipient.studentId,
      'studentName': recipient.studentName,
      'courseId': recipient.courseId,
      'courseName': recipient.courseName,
      'pdfUrl': pdfUrl,
      'qrCodeUrl': qrCodeUrl,
      'verificationCode': verificationCode,
      'generatedAt': FieldValue.serverTimestamp(),
      'score': recipient.score,
      'isVerified': false,
    });
  }

  Future<void> _sendNotification({
    required String recipientEmail,
    required String recipientName,
    required String certificateUrl,
    required String verificationCode,
  }) async {
    if (kIsWeb) {
      html.window.open(
        'mailto:$recipientEmail?subject=Your Certificate&body=Download: $certificateUrl%0D%0AVerification Code: $verificationCode',
        '_blank',
      );
    } else {
      const emailServiceUrl = 'https://api.emailservice.com/send';
      const apiKey = 'your_api_key';

      final response = await http.post(
        Uri.parse(emailServiceUrl),
        headers: {'Authorization': 'Bearer $apiKey'},
        body: jsonEncode({
          'to': recipientEmail,
          'subject': 'Your Certificate',
          'html': _buildEmailHtml(
              recipientName, certificateUrl, verificationCode),
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Email sending failed: ${response.body}');
      }
    }
  }

  String _buildEmailHtml(
      String name,
      String url,
      String code,
      ) =>
      '''
    <html>
      <body>
        <p>Dear $name,</p>
        <p>Your certificate is ready!</p>
        <p><a href="$url">Download Certificate</a></p>
        <p>Verification Code: <strong>$code</strong></p>
        <p>Best regards,<br/>The Education Team</p>
      </body>
    </html>
  ''';

  Future<Uint8List> _loadNetworkImage(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    throw Exception('Failed to load image: ${response.statusCode}');
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';


  double _calculateFontSize(double height) => height * 0.4;

  Rect _getSignaturePosition(CertificateTemplate template) {
    return template.editableRegions.firstWhere(
          (r) => r.id == 'signature',
      orElse: () => EditableRegion(
        id: 'default_sig',
        type: 'image',
        bounds: Rect.fromLTWH(
            100, PdfPageFormat.a4.height - 120, 200, 60),
      ),
    ).bounds;
  }

  Future<bool> verifyCertificate(String code) async {
    final snapshot = await _firestore
        .collection('certificates')
        .where('verificationCode', isEqualTo: code)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return false;

    await snapshot.docs.first.reference.update({'isVerified': true});
    return true;
  }
}
//
// extension on html.Window {
//   qrcode(int i, String s) {}
// }