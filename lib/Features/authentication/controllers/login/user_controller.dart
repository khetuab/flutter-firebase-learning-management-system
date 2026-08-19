import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../data/data_repositories/user_repository.dart';
import '../../../../models/app_user.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/loaders/loaders.dart';
import '../../../../utils/loaders/network_manager.dart';
import '../../../../utils/popup/full_screen_loader.dart';
import '../../screen/login/login_page.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final Rx<AppUser?> user = Rx<AppUser?>(null);
  String get userId => user.value?.id ?? '';

  final profileLoading = false.obs;
  final imageUploading = false.obs;
  final hidePassword = false.obs;
  final reAuthEmail = TextEditingController();
  final reAuthPassword = TextEditingController();

  Rx<AppUser> currentUser = AppUser.empty().obs;

  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    fetchUserRecord();
  }


  /// 🔁 Fetch Current User Data from Firestore
  Future<void> fetchUserRecord() async {
    try {
      profileLoading.value = true;
      final userData = await userRepository.fetchUserDetails();
      currentUser(userData);
    } catch (e) {
      currentUser(AppUser.empty());
    } finally {
      profileLoading.value = false;
    }
  }

  /// 💾 Save new user record in Firestore if not already
  Future<void> saveUserRecord(UserCredential? userCredentials) async {
    try {
      await fetchUserRecord();
      if (currentUser.value.id.isEmpty && userCredentials != null) {
        final nameParts = AppUser.nameParts(userCredentials.user!.displayName ?? '');
        final username = AppUser.generateUsername(userCredentials.user!.displayName ?? '');

        final newUser = AppUser(
          id: userCredentials.user!.uid,
          firstName: nameParts[0],
          lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          userName: username,
          email: userCredentials.user!.email ?? '',
          role: 'STUDENT', // default role
          profilePicture: userCredentials.user?.photoURL ?? '',
          phoneNumber: userCredentials.user?.phoneNumber ?? '',
          language: 'en',
          isActive: true,
          lastLogin: DateTime.now(),
          createdAt: DateTime.now(),
        );

        await userRepository.saveUserRecord(newUser);
      }
    } catch (e) {
      TLoader.warningSnackBar(
        title: 'Data Not Saved',
        message: 'Something went wrong while saving your user data.',
      );
    }
  }

  /// 🧹 Delete Account Confirmation Dialog
  void deleteAccountWarningPopup() {
    Get.defaultDialog(
      title: 'Delete Account',
      middleText:
      'Are you sure you want to delete your account permanently? This action cannot be undone.',
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
        ),
        onPressed: () => deleteUserAccount(),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Delete'),
        ),
      ),
      cancel: OutlinedButton(
        onPressed: () => Navigator.of(Get.overlayContext!).pop(),
        child: const Text('Cancel'),
      ),
    );
  }

  /// ❌ Delete User Account (Handles Google or Email users)
  Future<void> deleteUserAccount() async {
    TFullScreenLoader.openLoadingDialog(
        'Processing...', TImages.loadingAniamtion);
    final auth = AuthenticationRepository.instance;
    final provider = auth.authUser?.providerData.first.providerId ?? '';

    try {
      if (provider == 'google.com') {
        await auth.signInWithGoogle();
        await auth.deleteAccount();
        TFullScreenLoader.stopLoading();
        Get.offAll(() => const LoginPage());
      } else if (provider == 'password') {
        TFullScreenLoader.stopLoading();
        // Get.to(() => const ReAuthLoginForm());
      }
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(title: 'Error', message: e.toString());
    }
  }

  /// 🔐 Re-authenticate Email+Password before deleting
  Future<void> reAuthenticateAndDeleteEmailPasswordUser() async {
    try {
      TFullScreenLoader.openLoadingDialog(
          'Reauthenticating...', TImages.loadingAniamtion);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      if (!reAuthFormKey.currentState!.validate()) {
        TFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance.reAuthenticate(
        reAuthEmail.text.trim(),
        reAuthPassword.text.trim(),
      );

      await AuthenticationRepository.instance.deleteAccount();
      TFullScreenLoader.stopLoading();
      Get.offAll(() => const LoginPage());
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.warningSnackBar(title: 'Oh snap', message: e.toString());
    }
  }

  /// 📷 Upload and Update Profile Picture
  Future<void> uploadUserProfilePicture() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxHeight: 512,
        maxWidth: 512,
      );
      if (image != null) {
        imageUploading.value = true;

        final imageUrl = await userRepository.uploadImage(
          'Users/Images/Profile/',
          image,
        );

        await userRepository.updateSingleField({'profilePicture': imageUrl});
        currentUser.value.profilePicture = imageUrl;
        currentUser.refresh();

        TLoader.successSnackBar(
          title: 'Success',
          message: 'Your profile picture has been updated.',
        );
      }
    } catch (e) {
      TLoader.errorSnackBar(
        title: 'Upload Error',
        message: 'Something went wrong: $e',
      );
    } finally {
      imageUploading.value = false;
    }
  }
}