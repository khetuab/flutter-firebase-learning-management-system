import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/student/profile/widgets/profile_header.dart';

import '../controllers/profile_controller.dart';

class AccountSettings extends StatelessWidget {
  final ProfileController controller;

  const AccountSettings({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ProfileHeader(),
        const SizedBox(height: 32),
        ListTile(
          leading: const Icon(Icons.language, color: Colors.blue),
          title: const Text(
            'Language',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          trailing: Obx(() => DropdownButton<String>(
            value: controller.selectedLanguage,
            underline: Container(),
            icon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
            items: const [
              DropdownMenuItem(
                value: 'en',
                child: Text('English', style: TextStyle(fontFamily: 'Poppins')),
              ),
              DropdownMenuItem(
                value: 'es',
                child: Text('Spanish', style: TextStyle(fontFamily: 'Poppins')),
              ),
              DropdownMenuItem(
                value: 'fr',
                child: Text('French', style: TextStyle(fontFamily: 'Poppins')),
              ),
            ],
            onChanged: null, // Disabled for now
          )),
        ),
        Obx(() => SwitchListTile(
          secondary: const Icon(Icons.dark_mode, color: Colors.blue),
          title: const Text(
            'Dark Mode',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          value: controller.isDarkMode,
          onChanged: null, // Disabled for now
        )),
        Obx(() => SwitchListTile(
          secondary: const Icon(Icons.notifications, color: Colors.blue),
          title: const Text(
            'Notifications',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          value: controller.notificationsEnabled,
          onChanged: null, // Disabled for now
        )),
      ],
    );
  }
}