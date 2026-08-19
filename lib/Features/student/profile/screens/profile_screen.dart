import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header.dart';
import '../widgets/password_change_form.dart';
import '../widgets/learning_history.dart';
import '../widgets/account_settings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProfileController.instance;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Profile',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showEditProfileDialog(context, controller),
            ),
          ],
          bottom: TabBar(
            labelStyle: const TextStyle(fontFamily: 'Poppins'),
            tabs: const [
              Tab(icon: Icon(Icons.lock), text: 'Password'),
              Tab(icon: Icon(Icons.history), text: 'History'),
              Tab(icon: Icon(Icons.settings), text: 'Settings'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.user.id.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            children: [
              PasswordChangeForm(controller: controller),
              LearningHistory(controller: controller),
              AccountSettings(controller: controller),
            ],
          );
        }),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, ProfileController controller) {
    final firstNameController = TextEditingController(text: controller.user.firstName);
    final lastNameController = TextEditingController(text: controller.user.lastName);
    final phoneController = TextEditingController(text: controller.user.phoneNumber);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
              TextFormField(
                controller: lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
              TextFormField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: TextStyle(fontFamily: 'Poppins'),
                ),
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: controller.uploadProfilePicture,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Change Profile Picture',
                  style: TextStyle(fontFamily: 'Poppins'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.updateProfileInfo(
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                phoneNumber: phoneController.text,
              );
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }
}