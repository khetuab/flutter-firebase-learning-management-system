import 'dart:convert';
import 'dart:io';
import 'dart:html' as html;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../models/app_user.dart';
import '../../../../models/course.dart';

class CourseController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();

  final appUser = Rx<AppUser?>(null);
  final allCourses = <Course>[].obs;
  final courses = <Course>[].obs;
  final isLoading = false.obs;
  final selectedThumbnail = Rx<String?>(null);
  final errorMessage = RxString('');
  final selectedCourse = Rx<Course?>(null); // Added for certificate generation

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCurrentUser();
    await fetchCourses();
  }

  // In your CourseController
  final RxMap<String, bool> thumbnailLoadingStates = <String, bool>{}.obs;

  Future<void> preloadThumbnails(List<Course> courses) async {
    for (var course in courses) {
      if (course.thumbnailUrl.isNotEmpty) {
        thumbnailLoadingStates[course.id] = true;
        try {
          await precacheImage(NetworkImage(course.thumbnailUrl), Get.context!);
        } catch (e) {
          debugPrint('Failed to preload image: ${course.thumbnailUrl}');
        }
        thumbnailLoadingStates[course.id] = false;
      }
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      isLoading(true);
      final User? user = _auth.currentUser;
      if (user != null) {
        final userDoc = await _db.collection('Users').doc(user.uid).get();
        if (userDoc.exists) {
          appUser.value = AppUser.fromSnapshot(userDoc);
        }
      }
    } catch (e) {
      errorMessage.value = 'Failed to load user: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchCourses() async {
    try {
      isLoading(true);
      errorMessage.value = '';

      final coursesSnapshot = await _db.collection('Courses')
          .where('instructorId', isEqualTo: appUser.value!.id)
          .get();

      // Clear and update the main courses list
      courses.assignAll(coursesSnapshot.docs.map((doc) => Course.fromSnapshot(doc)));

      // Preload thumbnails in background
      WidgetsBinding.instance.addPostFrameCallback((_) {
        preloadThumbnails(courses);
      });

    } catch (e) {
      errorMessage.value = 'Failed to load courses: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  Future<void> _saveCourse(Course course, {bool isUpdate = false}) async {
    try {
      isLoading(true);
      errorMessage.value = '';

      final courseData = course.toMap()..['updatedAt'] = FieldValue.serverTimestamp();

      if (isUpdate) {
        await _db.collection('Courses').doc(course.id).update(courseData);
      } else {
        await _db.collection('Courses').add(courseData);
      }

      await fetchCourses();
      Get.back();
      Get.snackbar('Success', isUpdate ? 'Course updated' : 'Course created');
    } catch (e) {
      errorMessage.value = 'Failed to save course: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  Future<void> addCourse(Course course) => _saveCourse(course);
  Future<void> updateCourse(Course course) => _saveCourse(course, isUpdate: true);

  Future<void> deleteCourse(String courseId) async {
    try {
      isLoading(true);
      await _db.collection('Courses').doc(courseId).delete();
      await fetchCourses();
      Get.snackbar('Success', 'Course deleted');
    } catch (e) {
      errorMessage.value = 'Failed to delete course: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  Future<void> duplicateCourse(Course course) async {
    try {
      isLoading(true);
      final newCourse = course.copyWith(
        id: '',
        createdAt: DateTime.now(),
        updatedAt: null,
        status: 'DRAFT',
      );
      await _db.collection('Courses').add(newCourse.toMap());
      await fetchCourses();
      Get.snackbar('Success', 'Course duplicated');
    } catch (e) {
      errorMessage.value = 'Failed to duplicate course: $e';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  // KEEPING THE EXACT SAME IMAGE UPLOAD LOGIC
  Future<void> pickThumbnail() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );

      if (image == null) return;

      // Show preview immediately
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        selectedThumbnail.value = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      } else {
        selectedThumbnail.value = image.path;
      }

      // Upload in background
      isLoading(true);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = image.name.split('.').last;
      final ref = _storage.ref().child('course_thumbnails/$timestamp.$extension');

      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        await ref.putData(bytes, SettableMetadata(contentType: _getMimeType(extension)));
      } else {
        await ref.putFile(File(image.path));
      }

      // Update with permanent URL when upload completes
      selectedThumbnail.value = await ref.getDownloadURL();

    } catch (e) {
      Get.snackbar('Error', 'Failed to upload image: ${e.toString()}');
      selectedThumbnail.value = null;
    } finally {
      isLoading(false);
    }
  }

  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }

  // Computed properties for filtered lists
  List<Course> get publishedCourses => courses.where((c) => c.status.toLowerCase() == 'published').toList();
  List<Course> get draftCourses => courses.where((c) => c.status.toLowerCase() == 'draft').toList();
  List<Course> get archivedCourses => courses.where((c) => c.status.toLowerCase() == 'archived').toList();

  // New method to select a course for certificate generation
  void selectCourseForCertificate(Course course) {
    selectedCourse.value = course;
  }

  // Clear course selection
  void clearCourseSelection() {
    selectedCourse.value = null;
  }
}