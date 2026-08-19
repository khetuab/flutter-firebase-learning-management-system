import 'dart:convert';
import 'dart:io';
import 'dart:html' as html; // For web file upload
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:universal_html/html.dart' as html; // For web
import '../../../../models/app_user.dart';
import '../../../../utils/formatters/formatter.dart';

class ProfileController extends GetxController {
  static ProfileController get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();
  final Rx<AppUser> _user = AppUser.empty().obs;
  final RxString currentPassword = ''.obs;
  final RxString newPassword = ''.obs;
  final RxString confirmPassword = ''.obs;
  final RxBool _isDarkMode = false.obs;
  final RxString _selectedLanguage = 'en'.obs;
  final RxBool _notificationsEnabled = true.obs;
  final RxBool _showPassword = false.obs;
  final RxBool _isUploading = false.obs;

  // Cloudinary configuration
  final String _cloudName = 'your_cloud_name';
  final String _uploadPreset = 'your_upload_preset';
  final String _apiKey = 'your_api_key'; // Only needed if not using unsigned upload

  AppUser get user => _user.value;
  bool get isDarkMode => _isDarkMode.value;
  String get selectedLanguage => _selectedLanguage.value;
  bool get notificationsEnabled => _notificationsEnabled.value;
  bool get showPassword => _showPassword.value;
  bool get isUploading => _isUploading.value;

  void togglePasswordVisibility() => _showPassword.toggle();

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
    _loadPreferences();
  }

  Future<void> fetchUserData() async {
    try {
      final userDoc = await _firestore.collection('Users').doc(_auth.currentUser?.uid).get();
      if (userDoc.exists) {
        _user.value = AppUser.fromSnapshot(userDoc);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch user data');
    }
  }

  Future<void> uploadProfilePicture() async {
    try {
      _isUploading.value = true;

      // For mobile platforms
      if (!kIsWeb) {
        final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
        if (image == null) {
          _isUploading.value = false;
          return;
        }

        final File file = File(image.path);
        final String imageUrl = await _uploadToCloudinary(file);
        await updateProfileInfo(profilePicture: imageUrl, firstName: user.firstName, lastName: user.lastName);
      }
      // For web platform
      else {
        final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.click();

        uploadInput.onChange.listen((event) {
          final files = uploadInput.files;
          if (files != null && files.isNotEmpty) {
            final reader = html.FileReader();
            reader.readAsDataUrl(files[0]);
            reader.onLoadEnd.listen((event) async {
              final String imageUrl = await _uploadToCloudinaryWeb(files[0]);
              await updateProfileInfo(profilePicture: imageUrl, firstName: user.firstName, lastName: user.lastName);
            });
          }
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload image: ${e.toString()}');
    } finally {
      _isUploading.value = false;
    }
  }

  Future<String> _uploadToCloudinary(File file) async {
    try {
      final uri = Uri.parse(
          'https://api.cloudinary.com/v1_1/$_cloudName/image/upload?upload_preset=$_uploadPreset'
      );

      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: path.basename(file.path),
      ));

          final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final imageUrl = json.decode(responseData)['secure_url'];
        return imageUrl;
      } else {
        throw Exception('Failed to upload image to Cloudinary');
      }
    } catch (e) {
      throw Exception('Cloudinary upload error: $e');
    }
  }

  Future<String> _uploadToCloudinaryWeb(html.File file) async {
    try {
      final formData = html.FormData();
      formData.append('file', file as String);
      formData.append('upload_preset', _uploadPreset);
      formData.append('cloud_name', _cloudName);

      final response = await html.HttpRequest.request(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
        method: 'POST',
        sendData: formData,
      );

      if (response.status == 200) {
        final responseData = json.decode(response.responseText!);
        return responseData['secure_url'];
      } else {
        throw Exception('Failed to upload image to Cloudinary');
      }
    } catch (e) {
      throw Exception('Cloudinary upload error: $e');
    }
  }

  Future<void> updateProfileInfo({
    required String firstName,
    required String lastName,
    String? phoneNumber,
    String? profilePicture,
  }) async {
    try {
      await _firestore.collection('Users').doc(_user.value.id).update({
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber ?? _user.value.phoneNumber,
        'profilePicture': profilePicture ?? _user.value.profilePicture,
      });
      _user.update((val) {
        val?.firstName = firstName;
        val?.lastName = lastName;
        val?.phoneNumber = phoneNumber ?? val.phoneNumber;
        val?.profilePicture = profilePicture ?? val.profilePicture;
      });
      Get.snackbar('Success', 'Profile updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile');
    }
  }

  Future<void> changePassword() async {
    try {
      if (newPassword.value.isEmpty || confirmPassword.value.isEmpty) {
        throw Exception('Please fill all password fields');
      }

      if (newPassword.value != confirmPassword.value) {
        throw Exception('Passwords do not match');
      }

      final user = _auth.currentUser;
      final cred = EmailAuthProvider.credential(
        email: _user.value.email,
        password: currentPassword.value,
      );

      await user?.reauthenticateWithCredential(cred);
      await user?.updatePassword(newPassword.value);

      Get.snackbar('Success', 'Password changed successfully');
      currentPassword.value = '';
      newPassword.value = '';
      confirmPassword.value = '';
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> getCompletedCourses() async {
    try {
      final snapshot = await _firestore
          .collection('Enrollments')
          .where('userId', isEqualTo: _user.value.id)
          .where('status', isEqualTo: 'COMPLETED')
          .get();

      final courses = <Map<String, dynamic>>[];

      for (final doc in snapshot.docs) {
        final courseDoc = await _firestore.collection('courses').doc(doc['courseId']).get();
        if (courseDoc.exists) {
          courses.add({
            'courseId': doc['courseId'],
            'title': courseDoc['title'],
            'completedAt': doc['completedAt']?.toDate(),
            'score': doc['score'],
            'hasCertificate': doc['hasCertificate'] ?? false,
          });
        }
      }

      return courses;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch completed courses');
      return [];
    }
  }

  void updateLanguage(String language) {
    _selectedLanguage.value = language;
    _savePreferences();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode.value = value;
    _savePreferences();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled.value = value;
    _savePreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefDoc = await _firestore.collection('UserPreferences').doc(_user.value.id).get();
      if (prefDoc.exists) {
        _isDarkMode.value = prefDoc['darkMode'] ?? false;
        _selectedLanguage.value = prefDoc['language'] ?? 'en';
        _notificationsEnabled.value = prefDoc['notificationsEnabled'] ?? true;
      }
    } catch (e) {
      if (kDebugMode) print('Error loading preferences: $e');
    }
  }

  Future<void> _savePreferences() async {
    try {
      await _firestore.collection('UserPreferences').doc(_user.value.id).set({
        'darkMode': _isDarkMode.value,
        'language': _selectedLanguage.value,
        'notificationsEnabled': _notificationsEnabled.value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (kDebugMode) print('Error saving preferences: $e');
    }
  }
}