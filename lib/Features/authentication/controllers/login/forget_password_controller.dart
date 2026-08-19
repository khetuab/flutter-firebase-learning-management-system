import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../data/data_repositories/authentication_repository.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/loaders/loaders.dart';
import '../../../../utils/loaders/network_manager.dart';
import '../../../../utils/popup/full_screen_loader.dart';
import '../../screen/password_configuration/reset_password.dart';


class ForgetPasswordController extends GetxController {
  static ForgetPasswordController get instance => Get.find();

  final email = TextEditingController();
  GlobalKey<FormState> forgetpasswordformkey = GlobalKey<FormState>();

  sendPasswordResetEmail() async {
    try {
      TFullScreenLoader.openLoadingDialog('processing your request...', TImages.loadingAniamtion);
      final isConnected = await NetworkManager.instance.isConnected();
      if(!isConnected){TFullScreenLoader.stopLoading(); return;}

      if(!forgetpasswordformkey.currentState!.validate()){
        TFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance.sendPasswordResetEmail(email.text.trim());
      TFullScreenLoader.stopLoading();

      TLoader.successSnackBar(title: 'Email sent',message: 'Email link sent to reset your password'.tr);
      Get.to(() => ResetPassword(email : email.text.trim()));
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(title: 'oh snap',message: e.toString());
    }
  }

  resendPasswordResetEmail( String email) async {
    try {
      TFullScreenLoader.openLoadingDialog('processing your request...', TImages.loadingAniamtion);
      final isConnected = await NetworkManager.instance.isConnected();
      if(!isConnected){TFullScreenLoader.stopLoading(); return;}


      await AuthenticationRepository.instance.sendPasswordResetEmail(email);
      TFullScreenLoader.stopLoading();

      TLoader.successSnackBar(title: 'Email sent',message: 'Email link sent to reset your password'.tr);

    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoader.errorSnackBar(title: 'oh snap',message: e.toString());
    }

  }
}
