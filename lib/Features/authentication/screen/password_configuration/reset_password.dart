
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/authentication/screen/login/login_page.dart';

import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/constants/text_strings.dart';
import '../../../../utils/helper/helper_functions.dart';
import '../../controllers/login/forget_password_controller.dart';

class ResetPassword extends StatelessWidget {
  const ResetPassword({super.key, required this.email});
  final String email;
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(onPressed:()=> Get.back(), icon: const Icon(CupertinoIcons.clear))
        ],
      ),
      body:   SingleChildScrollView(
          child:Padding(
              padding: const EdgeInsets.all(TSizes.defaultSpace),
              child: Column(
                children: [
                  Image(image: const AssetImage(TImages.lightAppLogo), width: THelperFunctions.screenWidth()*0.6, ),
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  Text(email,style: Theme.of(context).textTheme.headlineMedium,textAlign: TextAlign.center,),

                  const SizedBox(height: TSizes.spaceBtwnItems),

                  Text('changeyourpasswordtitle'.tr,style: Theme.of(context).textTheme.headlineMedium,textAlign: TextAlign.center,),
                  const SizedBox(height: TSizes.spaceBtwnSections),

                  Text('changeyourpasswordsubtitle'.tr,style: Theme.of(context).textTheme.labelMedium,textAlign: TextAlign.center,),
                  const SizedBox(height: TSizes.spaceBtwnSections),

                  SizedBox(width: double.infinity,child: ElevatedButton(onPressed: ()=> Get.offAll(()=> const LoginPage()) ,child: Text('done'.tr),),),
                  const SizedBox(height: TSizes.spaceBtwnSections),
                  SizedBox(width: double.infinity,child:  TextButton(onPressed: ()=> ForgetPasswordController.instance.resendPasswordResetEmail(email) ,child: Text('done'.tr),),),
                ],
              )
          )
      ),
    );
  }
}
