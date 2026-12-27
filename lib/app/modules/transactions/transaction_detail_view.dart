import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import 'transactions_controller.dart';
import '../../core/errors/app_exception.dart';

class TransactionDetailView extends StatelessWidget {
  const TransactionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Get.arguments as TransactionItem;
    return FutureBuilder<TransactionItem>(
      future: Get.find<TransactionsController>().getDetail(item),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail transaksi')),
            body: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                  snapshot.error is AppException
                      ? (snapshot.error as AppException).message
                      : 'Data transaksi tidak dapat dimuat.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                  onPressed: () => Get.back<void>(),
                  child: const Text('Kembali')),
            ])),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final item = snapshot.data!;
        final color = item.isIncome ? AppTheme.forest : const Color(0xFFCC6B48);
        return Scaffold(
          appBar: AppBar(title: const Text('Detail transaksi')),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth > 600
                            ? 520
                            : constraints.maxWidth),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                              radius: 28,
                              backgroundColor: color.withOpacity(.1),
                              child: Icon(
                                  item.isIncome
                                      ? Icons.south_west_rounded
                                      : Icons.north_east_rounded,
                                  color: color)),
                          const SizedBox(height: 20),
                          Text(item.judul,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.ink)),
                          const SizedBox(height: 8),
                          Text(item.isIncome ? 'Pemasukan' : 'Pengeluaran',
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 24),
                          Text(AppFormatters.rupiah(item.nominal),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                      color: color,
                                      fontWeight: FontWeight.w800)),
                          const Divider(height: 36),
                          _DetailRow(
                              label: 'Tanggal',
                              value: AppFormatters.date(item.tanggal)),
                          const SizedBox(height: 16),
                          _DetailRow(
                              label: 'Catatan',
                              value: item.catatan?.trim().isNotEmpty == true
                                  ? item.catatan!
                                  : 'Tidak ada catatan'),
                          const SizedBox(height: 28),
                          OutlinedButton.icon(
                              onPressed: Get.back<void>,
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Kembali'),
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(50),
                                  foregroundColor: AppTheme.forest)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 86,
              child:
                  Text(label, style: const TextStyle(color: AppTheme.muted))),
          const Text(':  ', style: TextStyle(color: AppTheme.muted)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      color: AppTheme.ink, fontWeight: FontWeight.w500))),
        ],
      );
}
