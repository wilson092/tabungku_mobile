import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  final loading = true.obs;
  final errorMessage = RxnString();

  @override
  void onReady() {
    super.onReady();
    restoreSession();
  }

  Future<void> restoreSession() async {
    loading.value = true;
    errorMessage.value = null;
    try {
      final token = await Get.find<AuthRepository>().token();
      if (token == null || token.isEmpty) {
        Get.offAllNamed<void>(AppRoutes.login);
        return;
      }
      await Get.find<AuthRepository>().me();
      Get.offAllNamed<void>(AppRoutes.transactions);
    } on AppException catch (error) {
      if (error.requiresLogin) {
        await Get.find<AuthRepository>().logout();
        Get.offAllNamed<void>(AppRoutes.login);
        Get.snackbar('Sesi berakhir', error.message);
      } else {
        errorMessage.value = error.message;
      }
    } finally {
      loading.value = false;
    }
  }
}
