import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class AddTransactionController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();
  final type = 'pengeluaran'.obs;
  final date = DateTime.now().obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final draft = Get.arguments;
    if (draft is Map) {
      titleController.text = draft['judul']?.toString() ?? '';
      amountController.text = draft['nominal']?.toString() ?? '';
      noteController.text = draft['catatan']?.toString() ?? '';
      type.value = draft['jenis']?.toString() ?? 'pengeluaran';
      final savedDate = DateTime.tryParse(draft['tanggal']?.toString() ?? '');
      if (savedDate != null) date.value = savedDate;
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) date.value = selected;
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isSaving.value) return;
    final amount =
        int.tryParse(amountController.text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (amount == null || amount <= 0) return;
    isSaving.value = true;
    errorMessage.value = null;
    try {
      await Get.find<TransactionRepository>().create(TransactionItem(
        id: 0,
        judul: titleController.text.trim(),
        jenis: type.value,
        nominal: amount,
        tanggal: date.value,
        catatan: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      ));
      Get.back<bool>(result: true);
      Get.snackbar('Berhasil', 'Transaksi berhasil disimpan.');
    } on AppException catch (error) {
      if (error.requiresLogin) {
        final owner = Get.find<AuthRepository>().currentUsername;
        final draft = {
          'judul': titleController.text,
          'nominal': amountController.text,
          'catatan': noteController.text,
          'jenis': type.value,
          'tanggal': date.value.toIso8601String(),
        };
        await Get.find<AuthRepository>().logout();
        Get.offAllNamed<void>(AppRoutes.login, arguments: {
          'draftOwner': owner,
          'draft': draft,
        });
        Get.snackbar('Sesi berakhir', error.message);
        return;
      }
      errorMessage.value = error.message.contains('terlalu lama')
          ? 'Permintaan mungkin sudah diterima. Periksa daftar transaksi sebelum mengirim ulang.'
          : error.message;
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
