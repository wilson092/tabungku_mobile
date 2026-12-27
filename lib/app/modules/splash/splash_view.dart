import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import 'splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 76),
                const SizedBox(height: 18),
                const Text('TabungKu',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink)),
                const SizedBox(height: 6),
                const Text('Mulai kebiasaan baik hari ini',
                    style: TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 28),
                Obx(() => controller.errorMessage.value == null
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Column(children: [
                        Text(controller.errorMessage.value!,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(
                            onPressed: controller.restoreSession,
                            child: const Text('Coba lagi')),
                      ])),
              ],
            ),
          ),
        ),
      );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: AppTheme.mint,
            borderRadius: BorderRadius.circular(size * .32)),
        child: Icon(Icons.savings_rounded,
            size: size * .56, color: AppTheme.forest),
      );
}
