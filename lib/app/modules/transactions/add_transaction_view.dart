import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import 'add_transaction_controller.dart';

class AddTransactionView extends GetView<AddTransactionController> {
  const AddTransactionView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tambah transaksi')),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth > 600
                          ? 520
                          : constraints.maxWidth),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Catat uangmu',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.ink)),
                        const SizedBox(height: 6),
                        const Text('Isi detail transaksi dengan lengkap.',
                            style: TextStyle(color: AppTheme.muted)),
                        const SizedBox(height: 24),
                        const Text('Jenis transaksi',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Obx(() => Row(
                              children: [
                                Expanded(
                                    child: _TypeChoice(
                                        label: 'Pemasukan',
                                        icon: Icons.south_west_rounded,
                                        selected: controller.type.value ==
                                            'pemasukan',
                                        onTap: () => controller.type.value =
                                            'pemasukan')),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: _TypeChoice(
                                        label: 'Pengeluaran',
                                        icon: Icons.north_east_rounded,
                                        selected: controller.type.value ==
                                            'pengeluaran',
                                        onTap: () => controller.type.value =
                                            'pengeluaran')),
                              ],
                            )),
                        const SizedBox(height: 18),
                        const Text('Judul',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextFormField(
                            controller: controller.titleController,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                                hintText: 'Contoh: Belanja bulanan'),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Judul wajib diisi'
                                    : null),
                        const SizedBox(height: 18),
                        const Text('Nominal',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: controller.amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              hintText: '0', prefixText: 'Rp '),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '')
                                .replaceAll(RegExp(r'[^0-9]'), ''));
                            return parsed == null || parsed <= 0
                                ? 'Masukkan nominal lebih dari 0'
                                : null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text('Tanggal',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Obx(() => InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => controller.selectDate(context),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                    prefixIcon:
                                        Icon(Icons.calendar_today_outlined),
                                    suffixIcon:
                                        Icon(Icons.keyboard_arrow_down)),
                                child: Text(
                                    AppFormatters.date(controller.date.value)),
                              ),
                            )),
                        const SizedBox(height: 18),
                        const Text('Catatan (opsional)',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextFormField(
                            controller: controller.noteController,
                            minLines: 2,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                                hintText: 'Tambahkan catatan jika perlu')),
                        const SizedBox(height: 28),
                        Obx(() => Column(children: [
                              if (controller.errorMessage.value != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(controller.errorMessage.value!,
                                      style:
                                          const TextStyle(color: Colors.red)),
                                ),
                              ElevatedButton(
                                onPressed: controller.isSaving.value
                                    ? null
                                    : controller.save,
                                child: controller.isSaving.value
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2))
                                    : const Text('Simpan transaksi'),
                              ),
                            ])),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _TypeChoice extends StatelessWidget {
  const _TypeChoice(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
          decoration: BoxDecoration(
              color: selected ? AppTheme.mint : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: selected ? AppTheme.forest : const Color(0xFFE2E9E4))),
          child: Row(
            children: [
              Icon(icon,
                  size: 18, color: selected ? AppTheme.forest : AppTheme.muted),
              const SizedBox(width: 7),
              Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? AppTheme.forest : AppTheme.ink))),
            ],
          ),
        ),
      );
}
