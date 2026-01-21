import 'package:get/get.dart';
import 'package:yones/controller/auth_controller.dart';
import 'package:yones/controller/music_controller.dart';
import 'package:yones/controller/theme_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthController(), permanent: true);
    Get.put(MusicController(), permanent: true);
    Get.put(ThemeController(), permanent: true);
  }
}