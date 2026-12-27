import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import 'transactions_controller.dart';

class TransactionsView extends GetView<TransactionsController> {
  const TransactionsView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('TabungKu'),
          actions: [
            IconButton(
                tooltip: 'Keluar',
                onPressed: controller.logout,
                icon: const Icon(Icons.logout_rounded))
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('addTransactionButton'),
          onPressed: controller.openAdd,
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 700;
              final maxWidth = wide ? 720.0 : constraints.maxWidth;
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Obx(() => RefreshIndicator(
                        onRefresh: controller.loadTransactions,
                        child: ListView(
                          key:
                              const PageStorageKey<String>('transactions-list'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          children: [
                            const Text('Halo, Teman 👋',
                                style: TextStyle(
                                    fontSize: 15, color: AppTheme.muted)),
                            const SizedBox(height: 4),
                            Text('Kelola tabunganmu',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.ink)),
                            const SizedBox(height: 20),
                            if (controller.loading.value &&
                                controller.transactions.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(32),
                                child:
                                    Center(child: CircularProgressIndicator()),
                              )
                            else if (controller.errorMessage.value != null &&
                                controller.transactions.isEmpty)
                              Center(
                                  child: Column(children: [
                                Text(controller.errorMessage.value!,
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                    onPressed: controller.loadTransactions,
                                    child: const Text('Coba lagi')),
                              ]))
                            else ...[
                              _BalanceCard(balance: controller.balance),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                      child: _SummaryCard(
                                          label: 'Pemasukan',
                                          value: controller.income,
                                          icon: Icons.south_west_rounded,
                                          color: AppTheme.forest)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: _SummaryCard(
                                          label: 'Pengeluaran',
                                          value: controller.expense,
                                          icon: Icons.north_east_rounded,
                                          color: const Color(0xFFCC6B48))),
                                ],
                              ),
                              const SizedBox(height: 26),
                              Row(
                                children: [
                                  Expanded(
                                      child: Text('Transaksi terbaru',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.ink))),
                                  Text(
                                      '${controller.transactions.length} catatan',
                                      style: const TextStyle(
                                          fontSize: 12, color: AppTheme.muted)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (controller.errorMessage.value != null)
                                Text(controller.errorMessage.value!,
                                    style: const TextStyle(color: Colors.red))
                              else if (controller.transactions.isEmpty)
                                const _EmptyTransactions()
                              else
                                ...controller.transactions.map((item) =>
                                    _TransactionTile(
                                        item: item,
                                        onTap: () =>
                                            controller.openDetail(item))),
                              const SizedBox(height: 14),
                            ],
                          ],
                        ),
                      )),
                ),
              );
            },
          ),
        ),
      );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});
  final int balance;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
              colors: [Color(0xFF176B52), Color(0xFF2B8B6B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Expanded(
                  child: Text('Total saldo',
                      style: TextStyle(color: Colors.white70))),
              Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white.withOpacity(.8))
            ]),
            const SizedBox(height: 10),
            Text(AppFormatters.rupiah(balance),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            const Row(children: [
              Icon(Icons.savings_outlined, size: 16, color: Colors.white70),
              SizedBox(width: 6),
              Flexible(
                  child: Text('Sedikit demi sedikit jadi bukit',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white70, fontSize: 12)))
            ])
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color, size: 17),
              const SizedBox(width: 6),
              Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 12, color: AppTheme.muted)))
            ]),
            const SizedBox(height: 10),
            Text(AppFormatters.rupiah(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item, required this.onTap});
  final TransactionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = item.isIncome ? AppTheme.forest : const Color(0xFFCC6B48);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
            backgroundColor: color.withOpacity(.1),
            child: Icon(
                item.isIncome
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: color,
                size: 19)),
        title: Text(item.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppTheme.ink)),
        subtitle: Text(AppFormatters.date(item.tanggal),
            style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 130),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                  '${item.isIncome ? '+' : '−'}${AppFormatters.rupiah(item.nominal)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(height: 3),
              const Text('Lihat detail',
                  style: TextStyle(fontSize: 10, color: AppTheme.muted)),
            ],
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
  const _EmptyTransactions();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: const Column(children: [
          Icon(Icons.receipt_long_outlined, size: 40, color: AppTheme.muted),
          SizedBox(height: 10),
          Text('Belum ada transaksi',
              style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('Mulai catat pemasukan atau pengeluaranmu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted))
        ]),
      );
}
