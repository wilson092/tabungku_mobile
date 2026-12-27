import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tabungku_mobile/app/core/theme/app_theme.dart';
import 'package:tabungku_mobile/app/data/repositories/auth_repository.dart';
import 'package:tabungku_mobile/app/data/repositories/transaction_repository.dart';
import 'package:tabungku_mobile/app/data/models/transaction.dart';
import 'package:tabungku_mobile/app/modules/auth/auth_binding.dart';
import 'package:tabungku_mobile/app/modules/auth/login_view.dart';
import 'package:tabungku_mobile/app/modules/transactions/add_transaction_binding.dart';
import 'package:tabungku_mobile/app/modules/transactions/add_transaction_controller.dart';
import 'package:tabungku_mobile/app/modules/transactions/add_transaction_view.dart';
import 'package:tabungku_mobile/app/modules/transactions/transactions_binding.dart';
import 'package:tabungku_mobile/app/modules/transactions/transactions_view.dart';
import 'package:tabungku_mobile/app/routes/app_pages.dart';
import 'package:tabungku_mobile/app/routes/app_routes.dart';
import 'package:tabungku_mobile/main.dart';

void main() {
  setUpAll(() async => initializeDateFormatting('id_ID'));
  setUp(() {
    Get.testMode = true;
    Get.put<AuthRepository>(_FakeAuthRepository());
    Get.put<TransactionRepository>(_FakeTransactionRepository());
  });
  tearDown(() => Get.reset());
  testWidgets('app opens with the splash screen', (tester) async {
    await tester.pumpWidget(const TabungKuApp());
    expect(find.text('TabungKu'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('login validates required fields', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: const LoginView(),
      initialBinding: AuthBinding(),
    ));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Username wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });

  testWidgets('transaction dashboard fits a compact screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: const TransactionsView(),
      initialBinding: TransactionsBinding(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Kelola tabunganmu'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('wide transaction dashboard stays within its layout',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: const TransactionsView(),
      initialBinding: TransactionsBinding(),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('add button navigates to the bound add transaction form',
      (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      initialRoute: AppRoutes.transactions,
      getPages: AppPages.pages
          .where((page) =>
              page.name == AppRoutes.transactions ||
              page.name == AppRoutes.addTransaction)
          .toList(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('addTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('Tambah transaksi'), findsOneWidget);
    expect(find.text('Catat uangmu'), findsOneWidget);
    expect(Get.isRegistered<AddTransactionController>(), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add transaction form validates and renders at phone size',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: const AddTransactionView(),
      initialBinding: BindingsBuilder(() {
        TransactionsBinding().dependencies();
        AddTransactionBinding().dependencies();
      }),
    ));
    await tester.ensureVisible(find.text('Simpan transaksi'));
    await tester.tap(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(find.text('Masukkan nominal lebih dari 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('add transaction draft is restored from route arguments',
      (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                Get.toNamed<void>(AppRoutes.addTransaction, arguments: {
              'judul': 'Belanja draf',
              'nominal': '12000',
              'catatan': 'Dipulihkan',
              'jenis': 'pemasukan',
              'tanggal': '2026-10-01T00:00:00.000',
            }),
            child: const Text('Buka form'),
          ),
        ),
      ),
      getPages: AppPages.pages
          .where((page) => page.name == AppRoutes.addTransaction)
          .toList(),
    ));
    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();

    final controller = Get.find<AddTransactionController>();
    expect(controller.titleController.text, 'Belanja draf');
    expect(controller.amountController.text, '12000');
    expect(controller.noteController.text, 'Dipulihkan');
    expect(controller.type.value, 'pemasukan');
  });

  test('named routes include all required stage-one screens', () {
    final names = AppPages.pages.map((page) => page.name).toSet();
    expect(
        names,
        containsAll({
          AppRoutes.splash,
          AppRoutes.login,
          AppRoutes.transactions,
          AppRoutes.detail,
          AppRoutes.addTransaction,
        }));
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<String?> token() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTransactionRepository implements TransactionRepository {
  @override
  Future<List<TransactionItem>> list() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
