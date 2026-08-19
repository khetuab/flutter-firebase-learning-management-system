import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:learning_management_system/Features/authentication/screen/login/sign_up_screen.dart';
import 'package:learning_management_system/Features/authentication/screen/login/social_button.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../utils/painter/hexagon_background_painter_signup.dart';
import '../../../../utils/validators/validation.dart';
import '../../controllers/login/login_controller.dart';
import '../password_configuration/forget_password.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height / 2,
                color: TColors.primary,
              ),
            ],
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: HexagonBackgroundPainter(),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Card(
                  elevation: 4,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: isNarrow ? width : 400),
                    padding: const EdgeInsets.symmetric(
                      vertical: TSizes.spaceBtwnSections,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                    ),
                    child: Form(
                      key: controller.loginFormKey1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: controller.email,
                            validator: (value) => TValidator.validateEmail(value),
                            decoration:  InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(
                                  color: TColors.primary
                              )),
                              prefixIcon: Icon(Iconsax.direct_right),
                              labelText: 'Email',
                            ),
                          ),
                          const SizedBox(height: TSizes.spaceBtwnInputFields),
                          Obx(() => TextFormField(
                            controller: controller.password,
                            validator: (value) =>
                                TValidator.validateEmptyText('Password', value),
                            obscureText: controller.hidePassword.value,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15),borderSide: BorderSide(
                                color: TColors.primary
                              )),
                              prefixIcon: const Icon(Iconsax.password_check),
                              suffixIcon: IconButton(
                                onPressed: () => controller.hidePassword.value =
                                !controller.hidePassword.value,
                                icon: Icon(controller.hidePassword.value
                                    ? Iconsax.eye_slash
                                    : Iconsax.eye),
                              ),
                            ),
                          )),
                          const SizedBox(height: TSizes.spaceBtwnInputFields / 2),
                  
                          /// Remember Me & Forgot Password
                          Row(
                            children: [
                              Obx(() => Checkbox(
                                value: controller.rememberMe.value,
                                onChanged: (value) =>
                                controller.rememberMe.value = !controller.rememberMe.value,
                              )),
                              const Text('Remember me', style: TextStyle(fontSize: 12)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => Get.to(() => const ForgetPassword()),
                                child: const Text('Forgot Password?', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                  
                          const SizedBox(height: TSizes.spaceBtwnSections),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => controller.emailAndPasswordSignIn(),
                              child: const Text('Sign In'),
                            ),
                          ),
                          const SizedBox(height: TSizes.spaceBtwnSections),
                          TSocialButton(),
                          const SizedBox(height: TSizes.spaceBtwnSections),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Get.to(() => const SignUpScreen()),
                              child: const Text('Create Account'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
