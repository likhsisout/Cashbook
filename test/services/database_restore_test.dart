import 'dart:io';

import 'package:cashbook/models/debt_model.dart';
import 'package:cashbook/models/debt_payment_model.dart';
import 'package:cashbook/models/recurring_transaction_model.dart';
import 'package:cashbook/models/savings_transfer_model.dart';
import 'package:cashbook/models/transaction_model.dart';
import 'package:cashbook/providers/transaction_provider.dart';
import 'package:cashbook/services/csv_import_service.dart';
import 'package:cashbook/services/data_backup_service.dart';
import 'package:cashbook/services/data_integrity_service.dart';
import 'package:cashbook/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final db = DatabaseService.instance;
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cashbook_db_test');
    await databaseFactoryFfi.setDatabasesPath(tempDir.path);
  });

  tearDown(() async {
    await db.closeForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  final day = DateTime(2026, 9, 10, 12);

  // Ids are deliberately out of step with insert order, as they are in a
  // real backup, where rows are listed newest first.
  Future<void> restoreSample() {
    return db.replaceFromBackup(
      transactions: [
        CashTransaction(
          id: 10,
          type: 'income',
          amount: 5000,
          category: 'Salary',
          date: day,
          note: 'Pay',
        ),
        CashTransaction(
          id: 7,
          type: 'expense',
          amount: 300,
          category: 'Debt Payment',
          date: day,
          note: 'Debt payment • Rahim',
        ),
      ],
      customCategories: const [],
      settings: const {
        'currency_symbol': r'$',
        'app_lock_enabled': 'true',
        'google_user_email': 'someone@example.com',
      },
      budgets: const [],
      savingsTransfers: [
        SavingsTransfer(id: 2, type: 'deposit', amount: 900, date: day),
        SavingsTransfer(id: 5, type: 'withdraw', amount: 300, date: day),
      ],
      debts: [
        DebtItem(
          id: 3,
          direction: 'you_owe',
          person: 'Rahim',
          amount: 1000,
          createdAt: DateTime(2026, 9, 1),
          note: '',
        ),
      ],
      debtPayments: [
        DebtPayment(
          id: 1,
          debtId: 3,
          amount: 300,
          date: day,
          note: '',
          source: 'savings',
          transactionId: 7,
          savingsTransferId: 5,
        ),
      ],
      debtDueExtensions: const [],
      recurringTransactions: const [
        RecurringTransaction(
          title: 'Rent',
          amount: 8000,
          type: 'expense',
          category: 'Rent',
          dayOfMonth: 31,
        ),
      ],
    );
  }

  test('restore keeps debt payments linked to their own entries', () async {
    await restoreSample();

    final payment = (await db.getDebtPayments()).single;
    final transactions = await db.getTransactions();
    final savings = await db.getSavingsTransfers();

    final linkedTx =
        transactions.singleWhere((t) => t.id == payment.transactionId);
    expect(linkedTx.category, equals('Debt Payment'));
    expect(linkedTx.amount, equals(300));

    final linkedSavings =
        savings.singleWhere((s) => s.id == payment.savingsTransferId);
    expect(linkedSavings.type, equals('withdraw'));
    expect(linkedSavings.amount, equals(300));

    final result = await DataIntegrityService(db).run();
    expect(result.healthy, isTrue);
  });

  test('restore brings back recurring templates', () async {
    await restoreSample();

    final recurring = await db.getRecurringTransactions();
    expect(recurring.single.title, equals('Rent'));
    expect(recurring.single.dayOfMonth, equals(31));
  });

  test('restore leaves device-only settings alone', () async {
    await db.setSetting('app_lock_enabled', 'false');
    await db.setSetting('google_user_email', '');
    await db.setSetting('google_cloud_last_sync_time', '2026-09-01T00:00:00.000');
    await db.setSetting('currency_symbol', '৳');

    await restoreSample();

    expect(await db.getSetting('app_lock_enabled'), equals('false'));
    expect(await db.getSetting('google_user_email'), equals(''));
    expect(
      await db.getSetting('google_cloud_last_sync_time'),
      equals('2026-09-01T00:00:00.000'),
    );
    // Ordinary preferences still come from the backup.
    expect(await db.getSetting('currency_symbol'), equals(r'$'));
  });

  test('backup payload round-trips and omits device-only settings', () async {
    await restoreSample();
    await db.setSetting('app_lock_enabled', 'true');
    await db.setSetting('google_user_email', 'me@example.com');

    final service = DataBackupService(db);
    final payload = await service.buildBackupPayload();

    final settings = payload['settings'] as Map<String, String>;
    expect(settings.containsKey('app_lock_enabled'), isFalse);
    expect(settings.containsKey('google_user_email'), isFalse);
    expect(settings['currency_symbol'], equals(r'$'));
    expect(payload['recurringTransactions'], hasLength(1));

    // A second restore from that payload must stay consistent.
    await service.restoreFromJsonMap(payload);
    final payment = (await db.getDebtPayments()).single;
    final linkedTx = (await db.getTransactions())
        .singleWhere((t) => t.id == payment.transactionId);
    expect(linkedTx.category, equals('Debt Payment'));
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('integrity check reports a payment whose cash entry is gone', () async {
    await restoreSample();
    final payment = (await db.getDebtPayments()).single;
    await db.deleteTransaction(payment.transactionId!);

    final result = await DataIntegrityService(db).run();
    expect(
      result.issues.map((i) => i.title),
      contains('Debt payments missing their cash entry'),
    );
  });

  test('deleting a month keeps debt-linked cash entries', () async {
    await restoreSample();
    final provider = TransactionProvider(db);
    await provider.loadTransactions();

    final ok = await provider.deleteMonthTransactions(DateTime(2026, 9));
    expect(ok, isTrue);

    final remaining = await db.getTransactions();
    expect(remaining.single.category, equals('Debt Payment'));
    expect((await DataIntegrityService(db).run()).healthy, isTrue);
  });

  test('CSV import writes transactions and new categories', () async {
    final preview = CsvImportService.parseCsv(
      'Date,Type,Amount,Category,Note\n'
      '2026-09-02,expense,450,Street Food,Lunch\n'
      '2026-09-03,expense,120,Food,Tea\n',
    );

    final count = await CsvImportService(db).executeImport(preview.rows);
    expect(count, equals(2));

    expect(await db.getTransactions(), hasLength(2));
    final custom = await db.getCustomCategories();
    expect(custom.map((c) => c.name), equals(['Street Food']));
  });
}
