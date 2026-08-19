// lib/student/certificate/controller/certificate_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../models/certificate.dart';

class StudentCertificateController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String userId = Get.arguments['userId']; // Assuming user ID is passed

  // Updated controller method to fetch certificates
  Future<List<Certificate>> getCertificates() async {
    try {
      final querySnapshot = await _firestore
          .collection('certificates')
          .where('studentId', isEqualTo: userId)
          .get();

      final certificates = <Certificate>[];

      for (final doc in querySnapshot.docs) {
        final cert = Certificate.fromMap(doc.id, doc.data());

        // If courseName is missing, fetch it
        if (cert.courseName == null || cert.courseName!.isEmpty) {
          final courseName = await cert.getCourseName();
          certificates.add(cert.copyWith(courseName: courseName));
        } else {
          certificates.add(cert);
        }
      }

      return certificates;
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching certificates: $e');
      }
      throw Exception('Failed to load certificates');
    }
  }

  Future<List<Certificate>> searchCertificates(String query) async {
    try {
      final certificates = await getCertificates();
      return certificates
          .where((cert) =>
          cert.courseName!.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error searching certificates: $e');
      }
      throw Exception('Search failed');
    }
  }
}