import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:learning_management_system/Features/authentication/screen/login/social_button.dart';
import 'package:learning_management_system/utils/constants/sizes.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../utils/painter/hexagon_background_painter_signup.dart';
import '../../../../utils/validators/validation.dart';
import '../../controllers/signup/signup_controller.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SignUpController());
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
                child: Container(
                  constraints: BoxConstraints(maxWidth: isNarrow ? width : 600),
                  padding: EdgeInsets.symmetric(
                    vertical: TSizes.spaceBtwnSections,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFFFFFFF),
                    border: Border.all(color: TColors.primary, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Form(
                    key: controller.signupFormKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Iconsax.user_add, color: TColors.primary, size: 26),
                            const SizedBox(width: 8),
                            Text(
                              'Create Account',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: TColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: TSizes.spaceBtwnSections),

                        // First Name & Last Name Row (or Column for narrow screens)
                        isNarrow
                            ? Column(
                          children: [
                            _buildFirstNameField(controller),
                            const SizedBox(height: TSizes.spaceBtwnInputFields),
                            _buildLastNameField(controller),
                          ],
                        )
                            : Row(
                          children: [
                            Expanded(child: _buildFirstNameField(controller)),
                            const SizedBox(width: TSizes.spaceBtwnInputFields),
                            Expanded(child: _buildLastNameField(controller)),
                          ],
                        ),

                        const SizedBox(height: TSizes.spaceBtwnInputFields),
                        _buildUsernameField(controller),
                        const SizedBox(height: TSizes.spaceBtwnInputFields),
                        _buildEmailField(controller),
                        const SizedBox(height: TSizes.spaceBtwnInputFields),
                        _buildPhoneNumberField(controller),
                        const SizedBox(height: TSizes.spaceBtwnInputFields),

                        // Password & Confirm Password Row (or Column for narrow screens)
                        isNarrow
                            ? Column(
                          children: [
                            Obx(() => _buildPasswordField(controller)),
                            const SizedBox(height: TSizes.spaceBtwnInputFields),
                            Obx(() => _buildConfirmPasswordField(controller)),
                          ],
                        )
                            : Row(
                          children: [
                            Expanded(child: Obx(() => _buildPasswordField(controller))),
                            const SizedBox(width: TSizes.spaceBtwnInputFields),
                            Expanded(child: Obx(() => _buildConfirmPasswordField(controller))),
                          ],
                        ),

                        const SizedBox(height: TSizes.spaceBtwnInputFields),
                        _buildTermsSection(context, isNarrow),
                        const SizedBox(height: TSizes.spaceBtwnSections),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => controller.signup(),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'createaccount'.tr,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: TSizes.spaceBtwnSections),
                        TSocialButton(),
                      ],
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

  Widget _buildFirstNameField(SignUpController controller) {
    return TextFormField(
      controller: controller.firstname,
      validator: (value) => TValidator.validateEmptyText('First name', value),
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'firstname'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.user),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildLastNameField(SignUpController controller) {
    return TextFormField(
      controller: controller.lastname,
      validator: (value) => TValidator.validateEmptyText('Last name', value),
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'lastname'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.user),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildUsernameField(SignUpController controller) {
    return TextFormField(
      controller: controller.username,
      validator: (value) => TValidator.validateEmptyText('Username', value),
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'username'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.user_edit),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildEmailField(SignUpController controller) {
    return TextFormField(
      controller: controller.email,
      validator: (value) => TValidator.validateEmail(value),
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'email'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.direct),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildPhoneNumberField(SignUpController controller) {
    return TextFormField(
      controller: controller.phonenumber,
      validator: (value) => TValidator.validateEmptyText('Phone number', value),
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'phoneNo'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.call),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildPasswordField(SignUpController controller) {
    return TextFormField(
      controller: controller.password,
      validator: (value) => TValidator.validateEmptyText('Password', value),
      obscureText: controller.hidePassword.value,
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'password'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.password_check),
        suffixIcon: IconButton(
          onPressed: () => controller.hidePassword.value = !controller.hidePassword.value,
          icon: Icon(controller.hidePassword.value ? Iconsax.eye_slash : Iconsax.eye),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordField(SignUpController controller) {
    return TextFormField(
      controller: controller.confirmPassword,
      validator: (value) => TValidator.validateConfirmPassword(controller.password.text, value),
      obscureText: controller.hideConfirmPassword.value,
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: 'confirm_password'.tr,
        labelStyle: GoogleFonts.poppins(),
        prefixIcon: const Icon(Iconsax.password_check),
        suffixIcon: IconButton(
          onPressed: () => controller.hideConfirmPassword.value = !controller.hideConfirmPassword.value,
          icon: Icon(controller.hideConfirmPassword.value ? Iconsax.eye_slash : Iconsax.eye),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: TColors.primary, width: 2),
        ),
      ),
    );
  }
  Widget _buildTermsSection(BuildContext context, bool isNarrow) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(value: true, onChanged: null),
        ),
        const SizedBox(width: TSizes.spaceBtwnInputFields),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'iagreeto '.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
                TextSpan(
                  text: 'privacyPolicy'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: TColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: ' and '.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),
                TextSpan(
                  text: 'termsofuse'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: TColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }
}