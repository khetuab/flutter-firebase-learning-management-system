//import 'package:ecommerce_admin_panel/features/personalization/controllers/setting_controller.dart';
import 'package:get/get.dart';
import 'package:learning_management_system/Features/instructor/course/controllers/course_controller.dart';

import '../Features/authentication/controllers/login/forget_password_controller.dart';
import '../Features/authentication/controllers/login/user_controller.dart';
import '../Features/instructor/course_content/controllers/course_content_controller.dart';
import '../Features/student/profile/controllers/profile_controller.dart';
import '../data/data_repositories/authentication_repository.dart';
import '../data/data_repositories/user_repository.dart';

import '../utils/loaders/network_manager.dart';

class GeneralBindgs extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(()=>NetworkManager(),fenix: true);
    Get.lazyPut(()=>UserController(),fenix: true);
    Get.lazyPut(()=>CourseContentController(),fenix: true);
    Get.lazyPut(()=>UserRepository(),fenix: true);
    Get.lazyPut(()=>CourseController(),fenix: true);
    Get.lazyPut(()=>AuthenticationRepository(),fenix: true);
    Get.lazyPut(()=>ForgetPasswordController(),fenix: true);
    Get.lazyPut(() => ProfileController());
  }

}