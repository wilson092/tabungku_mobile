import 'package:get/get.dart';

import '../modules/auth/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/splash/splash_binding.dart';
import '../modules/splash/splash_view.dart';
import '../modules/transactions/add_transaction_binding.dart';
import '../modules/transactions/add_transaction_view.dart';
import '../modules/transactions/transaction_detail_view.dart';
import '../modules/transactions/transactions_binding.dart';
import '../modules/transactions/transactions_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
        name: AppRoutes.splash, page: SplashView.new, binding: SplashBinding()),
    GetPage<void>(
        name: AppRoutes.login, page: LoginView.new, binding: AuthBinding()),
    GetPage<void>(
        name: AppRoutes.transactions,
        page: TransactionsView.new,
        binding: TransactionsBinding()),
    GetPage<void>(name: AppRoutes.detail, page: TransactionDetailView.new),
    GetPage<dynamic>(
        name: AppRoutes.addTransaction,
        page: AddTransactionView.new,
        binding: AddTransactionBinding()),
  ];
}
