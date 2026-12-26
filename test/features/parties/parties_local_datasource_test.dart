import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoices_local_datasource.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource.dart';

void main() {
  late AppDatabase db;
  late InvoicesLocalDataSource invoicesDataSource;
  late PartiesLocalDataSource partiesDataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    invoicesDataSource = InvoicesLocalDataSource(
      database: db,
      invoicesDao: db.invoicesDao,
      productsDao: db.productsDao,
      stockMovementsDao: db.stockMovementsDao,
      partiesDao: db.partiesDao,
      paymentsDao: db.paymentsDao,
    );
    partiesDataSource = PartiesLocalDataSource(
      database: db,
      partiesDao: db.partiesDao,
      invoicesDao: db.invoicesDao,
      paymentsDao: db.paymentsDao,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'settles credit invoice from credit -> partial -> paid and logs payments',
    () async {
      final customerId = await db.partiesDao.insertParty(
        PartiesCompanion.insert(name: 'أحمد محمود', type: PartyType.customer),
      );
      final productId = await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: 1,
          name: 'زيت فتيس أوتوماتيك',
          quantity: const Value(10),
          sellPrice: const Value(250),
        ),
      );

      final created = await invoicesDataSource.createInvoiceAtomically(
        type: InvoiceType.sale,
        partyId: customerId,
        items: [
          CreateInvoiceLineInput(
            productId: productId,
            quantity: 2,
            unitPrice: 250,
          ),
        ],
        discount: 0,
        paymentStatus: PaymentStatus.credit,
        paidAmount: 0,
      );
      final invoiceId = created.invoice.id;
      expect(created.invoice.paidAmount, 0);
      expect(created.invoice.remainingAmount, 500);
      expect(created.invoice.paymentStatus, PaymentStatus.credit);

      await partiesDataSource.recordPaymentAtomically(
        partyId: customerId,
        invoiceId: invoiceId,
        amount: 200,
      );

      final afterPartial = await db.invoicesDao.getById(invoiceId);
      expect(afterPartial!.paidAmount, 200);
      expect(afterPartial.remainingAmount, 300);
      expect(afterPartial.paymentStatus, PaymentStatus.partial);

      await expectLater(
        () => partiesDataSource.recordPaymentAtomically(
          partyId: customerId,
          invoiceId: invoiceId,
          amount: 350,
        ),
        throwsA(isA<PartiesDataException>()),
      );

      await partiesDataSource.recordPaymentAtomically(
        partyId: customerId,
        invoiceId: invoiceId,
        amount: 300,
      );

      final afterFull = await db.invoicesDao.getById(invoiceId);
      expect(afterFull!.paidAmount, 500);
      expect(afterFull.remainingAmount, 0);
      expect(afterFull.paymentStatus, PaymentStatus.paid);

      final payments = await db.select(db.payments).get();
      expect(payments.length, 2);
      expect(payments.map((p) => p.amount).toList(), [200, 300]);
    },
  );

  test(
    'settles partial invoice to paid in a single remaining payment',
    () async {
      final customerId = await db.partiesDao.insertParty(
        PartiesCompanion.insert(name: 'محمد علي', type: PartyType.customer),
      );
      final productId = await db.productsDao.insertProduct(
        ProductsCompanion.insert(
          categoryId: 2,
          name: 'فلتر هواء',
          quantity: const Value(8),
          sellPrice: const Value(100),
        ),
      );

      final created = await invoicesDataSource.createInvoiceAtomically(
        type: InvoiceType.sale,
        partyId: customerId,
        items: [
          CreateInvoiceLineInput(
            productId: productId,
            quantity: 3,
            unitPrice: 100,
          ),
        ],
        discount: 0,
        paymentStatus: PaymentStatus.partial,
        paidAmount: 120,
      );

      expect(created.invoice.paidAmount, 120);
      expect(created.invoice.remainingAmount, 180);
      expect(created.invoice.paymentStatus, PaymentStatus.partial);

      await partiesDataSource.recordPaymentAtomically(
        partyId: customerId,
        invoiceId: created.invoice.id,
        amount: 180,
      );

      final settled = await db.invoicesDao.getById(created.invoice.id);
      expect(settled!.paidAmount, 300);
      expect(settled.remainingAmount, 0);
      expect(settled.paymentStatus, PaymentStatus.paid);

      final payments = await db.select(db.payments).get();
      expect(payments.length, 2);
    },
  );
}
