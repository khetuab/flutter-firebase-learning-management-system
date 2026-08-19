import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/utils/constants/image_strings.dart';
import 'package:learning_management_system/utils/loaders/loaders.dart';
import 'package:learning_management_system/utils/loaders/network_manager.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../data/data_repositories/user_repository.dart';
import '../../../../models/app_user.dart';
import '../../../../utils/popup/full_screen_loader.dart';
import '../../screen/password_configuration/verify_email_screen.dart';


class SignUpController extends GetxController {
  static SignUpController get instance => Get.find();

  final hidePassword = true.obs;
  final hideConfirmPassword = true.obs;
  final privacyPolicy = true.obs;

  final email = TextEditingController();
  final firstname = TextEditingController();
  final lastname = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final phonenumber = TextEditingController();

  GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();

  Future<void> signup() async {
    try {
      // Show loading UI
      TFullScreenLoader.openLoadingDialog('Signing you up...', TImages.loadingAniamtion);

      // Internet check
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      // Form validation
      if (!signupFormKey.currentState!.validate()) {
        TFullScreenLoader.stopLoading();
        return;
      }

      // Privacy policy check
      if (!privacyPolicy.value) {
        TFullScreenLoader.stopLoading();
        TLoader.warningSnackBar(
          title: 'Privacy Policy Required',
          message: 'You must accept the terms and conditions to proceed.',
        );
        return;
      }

      // Firebase Auth Registration
      final userCredential = await AuthenticationRepository.instance.registerWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
      );

      // Save Firestore user model
      final appUser = AppUser(
        id: userCredential.user!.uid,
        firstName: firstname.text.trim(),
        lastName: lastname.text.trim(),
        userName: username.text.trim(),
        email: email.text.trim(),
        phoneNumber: phonenumber.text.trim(),
        profilePicture: '',
        role: 'STUDENT',
        language: 'en',
        isActive: true,
        lastLogin: DateTime.now(),
        createdAt: Timestamp.now().toDate(),
      );

      await UserRepository.instance.saveUserRecord(appUser);

      // Success message

      TLoader.successSnackBar(
        title: 'Account Created',
        message: 'Verify your email address to activate your account.',
      );

      // Redirect to verify screen
      Get.to(() => VerifyEmailScreen(email: email.text.trim()));
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(title: 'Sign Up Failed', message: e.toString());
    }
  }

  Future<void> signupWithGoogle() async {
    try {
      TFullScreenLoader.openLoadingDialog('Setting up your account...', TImages.loadingAniamtion);

      // Check internet connection
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      // Sign in with Google (works for both sign-in and sign-up)
      final userCredential = await AuthenticationRepository.instance.signInWithGoogle();
      if (userCredential.user == null) {
        TFullScreenLoader.stopLoading();
        return;
      }

      final user = userCredential.user!;
      final isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;

      // Only save to Firestore if it's a new user (sign-up)
      if (isNewUser) {
        final nameParts = user.displayName?.split(' ') ?? [''];
        final appUser = AppUser(
          id: user.uid,
          firstName: nameParts.first,
          lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          userName: user.email!.split('@').first,
          email: user.email!,
          phoneNumber: user.phoneNumber ?? '',
          profilePicture: user.photoURL ?? '',
          role: 'STUDENT',
          language: 'en',
          isActive: true,
          lastLogin: DateTime.now(),
          createdAt: DateTime.now(),
        );

        await UserRepository.instance.saveUserRecord(appUser);
      }

      TFullScreenLoader.stopLoading();
      AuthenticationRepository.instance.screenRedirect();

    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(
        title: 'Google Sign-In Failed',
        message: e.toString(),
      );
    }
  }

}