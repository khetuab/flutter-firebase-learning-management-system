import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../utils/constants/sizes.dart';
import '../../../../utils/validators/validation.dart';
import '../../controllers/login/forget_password_controller.dart';

class ForgetPassword extends StatelessWidget {
  const ForgetPassword({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ForgetPasswordController());
    return Scaffold(
      appBar: AppBar(),
      body:  Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('forgetpasswordtitle'.tr,style: Theme.of(context).textTheme.headlineMedium,),
              const SizedBox(height: TSizes.spaceBtwnItems),
              Text('forgetpasswordsubtitle'.tr,style: Theme.of(context).textTheme.labelMedium,),
              const SizedBox(height: TSizes.spaceBtwnItems * 2),

              Form(
                key: controller.forgetpasswordformkey,
                child: TextFormField(
                  controller: controller.email,
                  validator: TValidator.validateEmail,
                  decoration: InputDecoration(
                      labelText: 'email'.tr,prefixIcon: Icon(Iconsax.direct_right)
                  ),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwnSections),

              SizedBox(width:double.infinity,child: ElevatedButton(onPressed: ()=> controller.sendPasswordResetEmail(),child:  Text('submit'.tr),),),
            ],
          )),
    );
  }
}
