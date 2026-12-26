import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource.dart';
import 'package:kaizen_auto/features/parties/data/repositories/parties_repository_impl.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_enums.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/add_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/get_open_invoices_for_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/record_payment_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/update_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/watch_parties_ledger_usecase.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_cubit.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_state.dart';

void main() {
  late AppDatabase db;
  late PartiesLocalDataSource ds;
  late PartiesListCubit cubit;
  late int customerId;
  late int supplierId;

  Future<int> seed(
    String number,
    InvoiceType type,
    int partyId,
    double total,
    double rem,
    PaymentStatus status,
    DateTime createdAt, {
    bool voided = false,
  }) => db.invoicesDao.insertInvoice(
    InvoicesCompanion.insert(
      invoiceNumber: number,
      type: type,
      partyId: Value(partyId),
      subtotal: total,
      total: total,
      paidAmount: Value(total - rem),
      remainingAmount: rem,
      paymentStatus: status,
      isVoided: Value(voided),
      createdAt: Value(createdAt),
    ),
  );

  Future<PartiesListState> nextLoaded(void Function() act) {
    final future = cubit.stream.firstWhere(
      (s) => s.status == PartiesListStatus.loaded,
    );
    act();
    return future;
  }

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    ds = PartiesLocalDataSource(
      database: db,
      partiesDao: db.partiesDao,
      invoicesDao: db.invoicesDao,
      paymentsDao: db.paymentsDao,
    );
    final repo = PartiesRepositoryImpl(localDataSource: ds);
    cubit = PartiesListCubit(
      watchPartiesLedgerUseCase: WatchPartiesLedgerUseCase(repository: repo),
      getOpenInvoicesForPartyUseCase: GetOpenInvoicesForPartyUseCase(
        repository: repo,
      ),
      addPartyUseCase: AddPartyUseCase(repository: repo),
      updatePartyUseCase: UpdatePartyUseCase(repository: repo),
      recordPaymentUseCase: RecordPaymentUseCase(repository: repo),
    );
    customerId = (await ds.insertParty(
      name: 'عميل الورش',
      type: PartyType.customer,
    )).id;
    supplierId = (await ds.insertParty(
      name: 'مورد الزيوت',
      type: PartyType.supplier,
    )).id;
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('filters all, thisWeek, thisMonth, and custom boundaries', () async {
    final anchor = DateTime(2026, 12, 26);
    final week = DateRangeFilter.thisWeek(anchor);
    final month = DateRangeFilter.thisMonth(anchor);
    final custom = DateRangeFilter.custom(
      DateTimeRange(start: DateTime(2026, 12, 10), end: DateTime(2026, 12, 15)),
    );
    final samples = [
      ('C-NOV', 100.0, DateTime(2026, 11, 30, 23, 59, 59)),
      ('C-MS', 200.0, DateTime(2026, 12, 1, 0, 0, 0)),
      ('C-CS', 300.0, DateTime(2026, 12, 10, 0, 0, 0)),
      ('C-CE', 400.0, DateTime(2026, 12, 15, 23, 59, 59)),
      ('C-WS', 500.0, DateTime(2026, 12, 20, 0, 0, 0)),
      ('C-WE', 600.0, DateTime(2026, 12, 26, 23, 59, 59)),
      ('C-NY', 700.0, DateTime(2027, 1, 1, 0, 0, 0)),
    ];
    for (final (num, amt, dt) in samples) {
      await seed(
        num,
        InvoiceType.sale,
        customerId,
        amt,
        amt,
        PaymentStatus.credit,
        dt,
      );
    }

    Future<double> balance([DateRangeFilter? f]) async =>
        (await ds
                .watchPartiesLedger(
                  type: PartyType.customer,
                  startDate: f?.startDate,
                  endDate: f?.endDate,
                )
                .first)
            .single
            .remainingBalance;

    expect(await balance(), 2800);
    expect(await balance(week), 1100);
    expect(await balance(month), 2000);
    expect(await balance(custom), 700);

    expect((await nextLoaded(cubit.startWatching)).totalRemainingBalance, 2800);
    expect(
      (await nextLoaded(() => cubit.setDateFilter(custom)))
          .totalRemainingBalance,
      700,
    );
    expect(
      (await nextLoaded(() => cubit.setDateFilter(week))).totalRemainingBalance,
      1100,
    );
    expect(
      (await nextLoaded(() => cubit.setDateFilter(month)))
          .totalRemainingBalance,
      2000,
    );
  });

  test('excludes voided invoices and isolates customer vs supplier', () async {
    await seed(
      'C-ACT',
      InvoiceType.sale,
      customerId,
      400,
      250,
      PaymentStatus.partial,
      DateTime(2026, 12, 20),
    );
    await seed(
      'C-VOID',
      InvoiceType.sale,
      customerId,
      900,
      900,
      PaymentStatus.credit,
      DateTime(2026, 12, 21),
      voided: true,
    );
    await seed(
      'S-ACT',
      InvoiceType.purchase,
      supplierId,
      750,
      750,
      PaymentStatus.credit,
      DateTime(2026, 12, 22),
    );

    final customersState = await nextLoaded(cubit.startWatching);
    expect(customersState.parties.single.remainingBalance, 250);
    expect(customersState.parties.single.activeInvoicesCount, 1);
    expect(customersState.totalRemainingBalance, 250);

    final suppliersState = await nextLoaded(
      () => cubit.setActiveType(LedgerPartyType.supplier),
    );
    expect(suppliersState.parties.single.remainingBalance, 750);
    expect(suppliersState.totalRemainingBalance, 750);
  });

  test('settles credit -> partial -> paid across installments', () async {
    final invoiceId = await seed(
      'C-SET',
      InvoiceType.sale,
      customerId,
      1000,
      1000,
      PaymentStatus.credit,
      DateTime(2026, 12, 20),
    );
    await expectLater(
      ds.recordPaymentAtomically(
        partyId: customerId,
        invoiceId: invoiceId,
        amount: 1200,
      ),
      throwsA(isA<PartiesDataException>()),
    );

    await ds.recordPaymentAtomically(
      partyId: customerId,
      invoiceId: invoiceId,
      amount: 400,
    );
    var inv = (await db.invoicesDao.getById(invoiceId))!;
    expect(inv.paymentStatus, PaymentStatus.partial);
    expect(inv.paidAmount, 400);
    expect(inv.remainingAmount, 600);

    await ds.recordPaymentAtomically(
      partyId: customerId,
      invoiceId: invoiceId,
      amount: 600,
    );
    inv = (await db.invoicesDao.getById(invoiceId))!;
    expect(inv.paymentStatus, PaymentStatus.paid);
    expect(inv.paidAmount, 1000);
    expect(inv.remainingAmount, 0);
    expect(await ds.getOpenInvoicesForParty(customerId), isEmpty);
    expect(await db.paymentsDao.watchByParty(customerId).first, hasLength(2));
  });
}
