import 'package:alma_desktop/core/config/app_routes.dart';
import 'package:alma_desktop/features/global/presentation/controllers/global_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _goToMainAfterSplash();
    });
  }

  Future<void> _goToMainAfterSplash() async {
    await GlobalController.to.authReady;
    if (isClosed) return;
    GlobalController.to.bootstrapCallsModule();
    Get.offAllNamed(AppRoutes.main);
  }
}
