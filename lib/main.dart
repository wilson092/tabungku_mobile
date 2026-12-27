import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/core/theme/app_theme.dart';
import 'app/data/providers/api_client.dart';
import 'app/data/repositories/auth_repository.dart';
import 'app/data/repositories/transaction_repository.dart';
import 'app/data/services/token_storage.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);
  Get.put<TokenStorage>(tokenStorage, permanent: true);
  Get.put<ApiClient>(apiClient, permanent: true);
  Get.put<AuthRepository>(AuthRepository(apiClient, tokenStorage),
      permanent: true);
  Get.put<TransactionRepository>(TransactionRepository(apiClient),
      permanent: true);
  runApp(const TabungKuApp());
}

class TabungKuApp extends StatelessWidget {
  const TabungKuApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: 'TabungKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        defaultTransition: Transition.cupertino,
      );
}
