import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:learning_management_system/data/data_repositories/user_repository.dart';

import '../../Features/authentication/screen/login/login_page.dart';
import '../../Features/instructor/dashboard/screens/dashboard_screen.dart';

class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  bool _redirectsPaused = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? get authUser => _auth.currentUser;

  /// Called once app is ready
  @override
  void onReady() {
    screenRedirect();
  }

  void pauseRedirects() {
    _redirectsPaused = true;
    print('[Auth] Redirects paused');
  }

  void resumeRedirects() {
    _redirectsPaused = false;
    print('[Auth] Redirects resumed');
  }

  void screenRedirect({bool forceRedirect = false}) async {
    try {
      if (_redirectsPaused) {
        print('[REDIRECT] Redirects paused, skipping navigation');
        return;
      }

      final currentRoute = Get.currentRoute;
      print('[REDIRECT] Current route: $currentRoute');

      // Skip redirect if we're already on a valid route
      final validRoutes = [
        '/TeacherDashboardScreen',
        '/StudentManagementScreen',
        '/AssessmentListScreen', // Add this
        '/StudentHomeScreen',
        '/AdminPanelScreen'
      ];

      if (!forceRedirect && validRoutes.contains(currentRoute)) {
        print('[REDIRECT] Already on valid route: $currentRoute');
        return;
      }

      await _auth.currentUser?.reload();
      final user = _auth.currentUser;
      if (user == null) {
        print('[REDIRECT] No user signed in');
        Get.offAll(() => const LoginPage());
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection("Users")
          .doc(user.uid)
          .get();

      if (!userDoc.exists || userDoc.data()?['role'] == null) {
        print('[REDIRECT] Missing or null role, redirecting to LoginPage');
        Get.offAll(() => const LoginPage());
        return;
      }

      final role = userDoc.data()!['role'].toString().toUpperCase();
      print('[REDIRECT] User role: $role');

      // Don't redirect if we're already on the correct screen
      switch (role) {
        case 'STUDENT':
          if (currentRoute != '/StudentHomeScreen') {
            Get.offAll(() => const StudentHomeScreen());
          }
          break;
        case 'TEACHER':
        case 'INSTRUCTOR':
          if (!currentRoute.startsWith('/Teacher') &&
              currentRoute != '/StudentManagementScreen' &&
              currentRoute != '/AssessmentListScreen') {
            Get.offAll(() => const TeacherDashboardScreen());
          }
          break;
        case 'ADMIN':
          if (currentRoute != '/AdminPanelScreen') {
            Get.offAll(() => const AdminPanelScreen());
          }
          break;
        default:
          Get.offAll(() => const LoginPage());
      }
    } catch (e) {
      print('[REDIRECT] Exception: $e');
      Get.offAll(() => const LoginPage());
    }
  }



  /// 🔐 Email login
  Future<UserCredential> loginWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    }  catch (e) {
      throw 'Login failed. Try again.';
    }
  }

  /// 🆕 Register with email
  Future<UserCredential> registerWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      throw 'Registration failed. Try again.';
    }
  }

  /// 📧 Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw 'Verification email failed to send.';
    }
  }

  /// 🔁 Send password reset
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw 'Failed to send reset email.';
    }
  }

  /// 🔒 Re-authentication before sensitive operations
  Future<void> reAuthenticate(String email, String password) async {
    try {
      final credential = EmailAuthProvider.credential(email: email, password: password);
      await _auth.currentUser!.reauthenticateWithCredential(credential);
    } catch (e) {
      throw 'Re-authentication failed.';
    }
  }

  /// ❌ Delete user & Firestore record
  Future<void> deleteAccount() async {
    try {
      await UserRepository.instance.removeUserRecord(_auth.currentUser!.uid);
      await _auth.currentUser?.delete();
    } catch (e) {
      throw 'Account deletion failed.';
    }
  }

  /// 🔐 Google login (web safe)
  Future<UserCredential> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // 🔹 WEB IMPLEMENTATION
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        return await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        // 🔹 MOBILE IMPLEMENTATION
        final GoogleSignIn googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
        );

        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) throw Exception('Google sign-in aborted');

        final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        return await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } catch (e) {
      throw Exception('Google login failed: $e');
    }
  }





  /// 🔓 Logout
  Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
      await _auth.signOut();
      Get.offAll(() => const LoginPage());
    } catch (e) {
      throw 'Logout failed.';
    }
  }
}

class StudentHomeScreen {
  const StudentHomeScreen();
}

class AdminPanelScreen {
  const AdminPanelScreen();
}