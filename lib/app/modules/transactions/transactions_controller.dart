import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../routes/app_routes.dart';

class TransactionsController extends GetxController {
  final transactions = <TransactionItem>[].obs;
  final loading = true.obs;
  final errorMessage = RxnString();

  @override
  void onReady() {
    super.onReady();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    loading.value = true;
    errorMessage.value = null;
    try {
      transactions.assignAll(await Get.find<TransactionRepository>().list());
    } on AppException catch (error) {
      errorMessage.value = error.message;
      if (error.requiresLogin) {
        _sessionExpired(error.message);
      }
    } finally {
      loading.value = false;
    }
  }

  int get balance => transactions.fold(
      0, (sum, item) => sum + (item.isIncome ? item.nominal : -item.nominal));
  int get income => transactions
      .where((item) => item.isIncome)
      .fold(0, (sum, item) => sum + item.nominal);
  int get expense => transactions
      .where((item) => !item.isIncome)
      .fold(0, (sum, item) => sum + item.nominal);

  void openDetail(TransactionItem item) =>
      Get.toNamed<void>(AppRoutes.detail, arguments: item);
  Future<void> openAdd() async {
    final result = await Get.toNamed<dynamic>(AppRoutes.addTransaction);
    if (result == true) await loadTransactions();
  }

  Future<TransactionItem> getDetail(TransactionItem item) =>
      Get.find<TransactionRepository>()
          .detail(item.id)
          .catchError((Object error) {
        if (error is AppException && error.requiresLogin) {
          _sessionExpired(error.message);
        }
        throw error;
      });

  Future<void> logout() async {
    await Get.find<AuthRepository>().logout();
    transactions.clear();
    Get.offAllNamed<void>(AppRoutes.login);
  }

  void _sessionExpired(String message) async {
    await Get.find<AuthRepository>().logout();
    transactions.clear();
    Get.offAllNamed<void>(AppRoutes.login);
    Get.snackbar('Sesi berakhir', message, snackPosition: SnackPosition.BOTTOM);
  }
}
