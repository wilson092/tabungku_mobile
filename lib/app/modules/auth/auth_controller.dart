import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/auth_repository.dart';
import '../transactions/transactions_controller.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isPasswordVisible = false.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  Future<void> login() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      await Get.find<AuthRepository>().login(
        usernameController.text.trim(),
        passwordController.text,
      );
      Get.delete<TransactionsController>(force: true);
      final arguments = Get.arguments;
      if (arguments is Map &&
          arguments['draftOwner'] == usernameController.text.trim() &&
          arguments['draft'] is Map) {
        Get.offAllNamed<void>(AppRoutes.transactions);
        Get.toNamed<void>(AppRoutes.addTransaction,
            arguments: arguments['draft']);
      } else {
        Get.offAllNamed<void>(AppRoutes.transactions);
      }
    } on AppException catch (error) {
      passwordController.clear();
      errorMessage.value = error.statusCode == 401
          ? 'Email/username atau kata sandi salah.'
          : error.message;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
