import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:learning_management_system/Features/authentication/controllers/login/user_controller.dart';
import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../data/data_repositories/user_repository.dart';
import '../../../../models/app_user.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/loaders/loaders.dart';
import '../../../../utils/loaders/network_manager.dart';
import '../../../../utils/popup/full_screen_loader.dart';


class LoginController extends GetxController {
  final rememberMe = false.obs;
  final hidePassword = false.obs;
  final localStorage = GetStorage();
  final email = TextEditingController();
  final password = TextEditingController();
  GlobalKey<FormState> loginFormKey1 = GlobalKey<FormState>();
  final userController = Get.put(UserController());



  Future<void> emailAndPasswordSignIn() async {
    try {
      print('[DEBUG] Starting email/password login process...');
      TFullScreenLoader.openLoadingDialog('መረጃዎ በሂደት ላይ ነው', TImages.loadingAniamtion);

      // ✅ Check internet connection
      final isConnected = await NetworkManager.instance.isConnected();
      print('[DEBUG] Network connected: $isConnected');
      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        TLoader.errorSnackBar(title: 'No Internet', message: 'Please check your connection');
        return;
      }

      // ✅ Validate login form
      final isFormValid = loginFormKey1.currentState!.validate();
      print('[DEBUG] Form validation passed: $isFormValid');
      if (!isFormValid) {
        TFullScreenLoader.stopLoading();
        return;
      }

      // ✅ Attempt login
      print('[DEBUG] Attempting to login with email: ${email.text.trim()}');
      final userCredential = await AuthenticationRepository.instance.loginWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
      );

      // ✅ Check login success
      if (userCredential.user == null) {
        print('[DEBUG] Login failed — userCredential.user is null');
        TFullScreenLoader.stopLoading();
        TLoader.errorSnackBar(title: 'Login Failed', message: 'No user found.');
        return;
      }

      print('[DEBUG] Login successful for user: ${userCredential.user!.uid}, email: ${userCredential.user!.email}');

      // ✅ FirebaseAuth already handles session persistence for web
      // You can add persistence setting explicitly for web:
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

      // ✅ Finish
      TFullScreenLoader.stopLoading();

      print('[DEBUG] Calling screenRedirect()...');
      AuthenticationRepository.instance.screenRedirect();

    } catch (e, stackTrace) {
      print('[ERROR] Exception during login: $e');
      print('[STACKTRACE] $stackTrace');
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(title: 'Oh snap', message: e.toString());
    }
  }


  Future<void> googleSignin() async {
    try {
      debugPrint('[googleSignin] Starting sign-in...');

      TFullScreenLoader.openLoadingDialog('መረጃዎ በሂደት ላይ ነው', TImages.loadingAniamtion);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        TFullScreenLoader.stopLoading();
        TLoader.errorSnackBar(title: 'Connection Error', message: 'No internet.');
        return;
      }

      final userCredential = await AuthenticationRepository.instance.signInWithGoogle();

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) throw 'Firebase user is null.';

      debugPrint('[googleSignin] Firebase User UID: ${firebaseUser.uid}');

      // ✅ Check if user already exists in Firestore
      final userExists = await UserRepository.instance.userExists(firebaseUser.uid);
      debugPrint('[googleSignin] User exists in Firestore: $userExists');

      // 🟢 Only create Firestore record if the user is new
      if (!userExists) {
        final nameParts = firebaseUser.displayName?.split(' ') ?? [''];
        final newUser = AppUser(
          id: firebaseUser.uid,
          firstName: nameParts.first,
          lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          userName: firebaseUser.email?.split('@').first ?? '',
          email: firebaseUser.email ?? '',
          phoneNumber: firebaseUser.phoneNumber ?? '',
          profilePicture: firebaseUser.photoURL ?? '',
          role: 'STUDENT',
          language: 'en',
          isActive: true,
          lastLogin: DateTime.now(),
          createdAt: DateTime.now(),
        );

        debugPrint('[googleSignin] Saving new user: ${newUser.toJson()}');
        await UserRepository.instance.saveUserRecord(newUser);
      } else {
        debugPrint('[googleSignin] Existing user — skipping save.');
      }

      TFullScreenLoader.stopLoading();
      debugPrint('[googleSignin] Redirecting...');
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      debugPrint('[googleSignin] Error: $e');
      TLoader.errorSnackBar(title: 'Google Sign-In Failed', message: e.toString());
    }
  }



}