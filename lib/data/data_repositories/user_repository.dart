import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../bindings/firebase_exception.dart';
import '../../bindings/format_exception.dart';
import '../../models/app_user.dart';
import 'authentication_repository.dart';



class UserRepository extends GetxController {
  static UserRepository get instance => Get.find();


  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<bool> userExists(String uid) async {
    final doc = await _db.collection("Users").doc(uid).get();
    return doc.exists;
  }
  /// 🔒 Save user data to Firestore
  Future<void> saveUserRecord(AppUser user) async {
    try {
      final userMap = user.toJson();
      print('[saveUserRecord] Saving user: ${userMap.toString()}');

      await _db.collection("Users").doc(user.id).set(userMap);
      print('[saveUserRecord] User saved successfully!');
    } on FirebaseException catch (e) {
      print('[saveUserRecord] FirebaseException: ${e.message}');
      throw TFirebaseException(e.code).message;
    } on FormatException {
      print('[saveUserRecord] FormatException');
      throw TFormatException('').message;
    } catch (e) {
      print('[saveUserRecord] Unknown error: $e');
      throw 'Something went wrong. Please try again.';
    }
  }

  /// 🔎 Check if user exists in Firestore (to detect new users)
  Future<bool> isNewUser(String userId) async {
    try {
      final doc = await _db.collection("Users").doc(userId).get();
      return !doc.exists;
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException {
      throw TFormatException('').message;
    } catch (e) {
      throw 'Unable to verify user existence.';
    }
  }


  /// 🔁 Fetch user details based on current Firebase auth user
  Future<AppUser> fetchUserDetails() async {
    try {
      final uid = AuthenticationRepository.instance.authUser?.uid;
      final docSnapshot = await _db.collection("Users").doc(uid).get();

      if (docSnapshot.exists) {
        return AppUser.fromSnapshot(docSnapshot);
      } else {
        return AppUser.empty();
      }
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException {
      throw TFormatException('').message;
    } catch (e) {
      throw 'Unable to fetch user details.';
    }
  }

  /// ✏️ Update full user record
  Future<void> updateUserDetails(AppUser updatedUser) async {
    try {
      await _db.collection("Users").doc(updatedUser.id).update(updatedUser.toJson());
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException {
      throw TFormatException('').message;
    } catch (e) {
      throw 'Failed to update user details.';
    }
  }

  /// 🧩 Update only selected fields (e.g., profilePicture, language)
  Future<void> updateSingleField(Map<String, dynamic> fields) async {
    try {
      final uid = AuthenticationRepository.instance.authUser?.uid;
      await _db.collection("Users").doc(uid).update(fields);
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException {
      throw TFormatException('').message;
    } catch (e) {
      throw 'Field update failed.';
    }
  }

  /// ❌ Delete user record (for account deletion)
  Future<void> removeUserRecord(String userId) async {
    try {
      await _db.collection("Users").doc(userId).delete();
    } on FirebaseException catch (e) {
      throw TFirebaseException(e.code).message;
    } on FormatException {
      throw TFormatException('').message;
    } catch (e) {
      throw 'User deletion failed.';
    }
  }

  /// 🖼️ Upload user image and return download URL using Cloudinary
  Future<String> uploadImage(String path, XFile image) async {
    try {
      // Initialize Cloudinary (you might want to do this once in a separate service)
      final cloudinary = Cloudinary.signedConfig(
        cloudName: 'deygdefma', // Replace with your Cloudinary cloud name
        apiKey: 'unsigned_uploads',       // Replace with your Cloudinary API key
        apiSecret: 'your_api_secret', // Replace with your Cloudinary API secret
      );

      // Upload the image to Cloudinary
      final response = await cloudinary.upload(
        file: image.path,
        fileBytes: await image.readAsBytes(),
        resourceType: CloudinaryResourceType.image,
        folder: path, // Use the provided path as folder
        fileName: image.name,
        // Additional options you might want to consider:
        // transformation: Transformation()
        //   .width(500).height(500).crop('fill')
        //   .quality('auto:good'),
      );

      if (response.isSuccessful) {
        return response.secureUrl!; // Returns the secure URL
      } else {
        throw 'Cloudinary upload failed: ${response.error?.toString()}';
      }
    } on FormatException {
      throw 'Invalid image format.';
    } catch (e) {
      throw 'Image upload failed: ${e.toString()}';
    }
  }
}