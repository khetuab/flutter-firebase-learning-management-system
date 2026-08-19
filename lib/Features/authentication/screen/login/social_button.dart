import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/constants/image_strings.dart';
import '../../../../../utils/constants/sizes.dart';
import '../../controllers/login/login_controller.dart';

class TSocialButton extends StatelessWidget {
  const TSocialButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LoginController());
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
            decoration: BoxDecoration(border: Border.all(color: TColors.grey),borderRadius: BorderRadius.circular(100)),
            child : IconButton(
              onPressed: ()=> controller.googleSignin(),
              icon: const Image(
                  width: TSizes.iconmd,
                  height: TSizes.iconmd,
                  image:AssetImage("assets/google.png")
              ),
            )
        ),
        const SizedBox(width: TSizes.spaceBtwnItems),

        Container(
            decoration: BoxDecoration(border: Border.all(color: TColors.grey),borderRadius: BorderRadius.circular(100)),
            child : IconButton(
              onPressed: (){},
              icon: const Image(
                  width: TSizes.iconmd,
                  height: TSizes.iconmd,
                  image:NetworkImage("assets/facebook.png")
              ),
            )
        ),
      ],
    );
  }
}
