import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';

import 'editable_region.dart';

class CertificateTemplate {
  final String id;
  final String title;
  final String backgroundUrl; // URL or asset path
  final List<EditableRegion> editableRegions;
  final String defaultMessage;
  final DateTime createdAt;
  final String? logoPosition; // 'top-left', 'top-right', etc.

  CertificateTemplate({
    required this.id,
    required this.title,
    required this.backgroundUrl,
    required this.defaultMessage,
    this.editableRegions = const [],
    this.logoPosition,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  CertificateTemplate ensureDefaultRegions() {
    final defaultRegions = [
      EditableRegion(
        id: 'main_message',
        type: 'text',
        bounds: Rect.fromLTWH(50, 150, 500, 100),
        defaultText: 'This certifies that [Name] has completed [Course]',
      ),
      EditableRegion(
        id: 'qr_code',
        type: 'image',
        bounds: Rect.fromLTWH(
            PdfPageFormat.a4.width - 110,
            PdfPageFormat.a4.height - 110,
            80,
            80
        ),
        defaultText: '',
      ),
    ];

    return CertificateTemplate(
      id: id,
      title: title,
      backgroundUrl: backgroundUrl,
      defaultMessage: defaultMessage,
      editableRegions: [
        ...defaultRegions.where((dr) =>
        !editableRegions.any((er) => er.id == dr.id)),
        ...editableRegions,
      ],
      logoPosition: logoPosition,
      createdAt: createdAt,
    );
  }
  factory CertificateTemplate.fromJson(Map<String, dynamic> json) {
    return CertificateTemplate(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Untitled Template',
      backgroundUrl: json['backgroundUrl'] ?? '',
      defaultMessage: json['defaultMessage'] ?? 'Certificate of Completion',
      editableRegions: (json['editableRegions'] as List?)
          ?.map((e) => EditableRegion.fromJson(e))
          .toList() ?? [],
      logoPosition: json['logoPosition'],
      createdAt: json['createdAt'] != null
          ? _parseFirestoreDate(json['createdAt'])
          : DateTime.now(),
    );
  }

  static DateTime _parseFirestoreDate(dynamic date) {
    if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return DateTime.parse(date);
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'backgroundUrl': backgroundUrl,
    'defaultMessage': defaultMessage,
    'editableRegions': editableRegions.map((e) => e.toJson()).toList(),
    'logoPosition': logoPosition,
    'createdAt': createdAt.toIso8601String(),
  };
}
