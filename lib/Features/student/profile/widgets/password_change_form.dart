import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/student/profile/widgets/profile_header.dart';

import '../controllers/profile_controller.dart';

class PasswordChangeForm extends StatelessWidget {
  final ProfileController controller;

  const PasswordChangeForm({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const ProfileHeader(),
          const SizedBox(height: 32),
          Obx(() => TextFormField(
            obscureText: !controller.showPassword,
            decoration: InputDecoration(
              labelText: 'Current Password',
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showPassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
            onChanged: (value) => controller.currentPassword.value = value,
          )),
          const SizedBox(height: 16),
          Obx(() => TextFormField(
            obscureText: !controller.showPassword,
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showPassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
            onChanged: (value) => controller.newPassword.value = value,
          )),
          const SizedBox(height: 16),
          Obx(() => TextFormField(
            obscureText: !controller.showPassword,
            decoration: InputDecoration(
              labelText: 'Confirm New Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showPassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
            onChanged: (value) => controller.confirmPassword.value = value,
          )),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: controller.changePassword,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Change Password',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}