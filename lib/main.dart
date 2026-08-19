import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:learning_management_system/bindings/general_bindings.dart';
import 'package:learning_management_system/utils/constants/colors.dart';

import 'firebase_options.dart';
import 'onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  runApp(const DinarApp());
}

class DinarApp extends StatelessWidget {
  const DinarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: GeneralBindgs(),
      debugShowCheckedModeBanner: false,
      title: 'Dinar LMS',
      theme: ThemeData(
        primaryColor: TColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: TColors.primary,
          primary: TColors.primary,
          secondary: Colors.white,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: TColors.primary,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: TColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Poppins',
        ),
      ),
      home: const OnBoardingScreen(),
    );
  }
}
