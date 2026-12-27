import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../splash/splash_view.dart';
import 'auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth =
                  constraints.maxWidth > 480 ? 420.0 : constraints.maxWidth;
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BrandMark(size: 58),
                          const SizedBox(height: 30),
                          Text('Selamat datang 👋',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.ink)),
                          const SizedBox(height: 8),
                          const Text(
                              'Masuk untuk mengelola tabunganmu dengan lebih mudah.',
                              style: TextStyle(
                                  color: AppTheme.muted, height: 1.5)),
                          const SizedBox(height: 28),
                          const Text('Username',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('usernameField'),
                            controller: controller.usernameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                                hintText: 'Masukkan username',
                                prefixIcon: Icon(Icons.person_outline)),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Username wajib diisi'
                                    : null,
                          ),
                          const SizedBox(height: 18),
                          const Text('Kata sandi',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Obx(() => TextFormField(
                                key: const Key('passwordField'),
                                controller: controller.passwordController,
                                obscureText:
                                    !controller.isPasswordVisible.value,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => controller.login(),
                                decoration: InputDecoration(
                                  hintText: 'Masukkan kata sandi',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: controller.isPasswordVisible.value
                                        ? 'Sembunyikan kata sandi'
                                        : 'Tampilkan kata sandi',
                                    onPressed:
                                        controller.togglePasswordVisibility,
                                    icon: Icon(
                                        controller.isPasswordVisible.value
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined),
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? 'Kata sandi wajib diisi'
                                        : null,
                              )),
                          const SizedBox(height: 24),
                          Obx(() => Column(children: [
                                if (controller.errorMessage.value != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Text(controller.errorMessage.value!,
                                        style:
                                            const TextStyle(color: Colors.red)),
                                  ),
                                ElevatedButton(
                                  onPressed: controller.isLoading.value
                                      ? null
                                      : controller.login,
                                  child: controller.isLoading.value
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2))
                                      : const Text('Masuk'),
                                ),
                              ])),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
}
