import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoices_local_datasource.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';

void main() {
  late AppDatabase db;
  late InvoicesLocalDataSource dataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = InvoicesLocalDataSource(
      database: db,
      invoicesDao: db.invoicesDao,
      productsDao: db.productsDao,
      stockMovementsDao: db.stockMovementsDao,
      partiesDao: db.partiesDao,
      paymentsDao: db.paymentsDao,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> seedProduct({required String name, required double quantity}) {
    return db.productsDao.insertProduct(
      ProductsCompanion.insert(
        categoryId: 1,
        name: name,
        quantity: Value(quantity),
        purchasePrice: const Value(100),
        sellPrice: const Value(150),
      ),
    );
  }

  test('purchase and sale atomically update stock and log movements', () async {
    final productId = await seedProduct(name: 'زيت محرك 5W-30', quantity: 10);

    final purchaseRow = await dataSource.createInvoiceAtomically(
      type: InvoiceType.purchase,
      partyId: null,
      items: [
        CreateInvoiceLineInput(
          productId: productId,
          quantity: 5,
          unitPrice: 100,
        ),
      ],
      discount: 0,
      paymentStatus: PaymentStatus.paid,
      paidAmount: 500,
    );

    final afterPurchase = await db.productsDao.getById(productId);
    expect(afterPurchase!.quantity, 15);

    final saleRow = await dataSource.createInvoiceAtomically(
      type: InvoiceType.sale,
      partyId: null,
      items: [
        CreateInvoiceLineInput(
          productId: productId,
          quantity: 4,
          unitPrice: 150,
        ),
      ],
      discount: 0,
      paymentStatus: PaymentStatus.paid,
      paidAmount: 600,
    );

    final afterSale = await db.productsDao.getById(productId);
    expect(afterSale!.quantity, 11);

    final movements = await db.select(db.stockMovements).get();
    expect(movements.length, 2);

    final purchaseMov = movements.firstWhere(
      (m) => m.referenceId == purchaseRow.invoice.id,
    );
    expect(purchaseMov.type, StockMovementType.purchase);
    expect(purchaseMov.quantityDelta, 5);

    final saleMov = movements.firstWhere(
      (m) => m.referenceId == saleRow.invoice.id,
    );
    expect(saleMov.type, StockMovementType.sale);
    expect(saleMov.quantityDelta, -4);
  });

  test(
    'rejects sale when requested quantity exceeds stock (including duplicates)',
    () async {
      final productId = await seedProduct(name: 'فلتر زيت أصلي', quantity: 3);

      await expectLater(
        () => dataSource.createInvoiceAtomically(
          type: InvoiceType.sale,
          partyId: null,
          items: [
            CreateInvoiceLineInput(
              productId: productId,
              quantity: 4,
              unitPrice: 80,
            ),
          ],
          discount: 0,
          paymentStatus: PaymentStatus.paid,
          paidAmount: 320,
        ),
        throwsA(isA<InvoicesDataException>()),
      );

      await expectLater(
        () => dataSource.createInvoiceAtomically(
          type: InvoiceType.sale,
          partyId: null,
          items: [
            CreateInvoiceLineInput(
              productId: productId,
              quantity: 2,
              unitPrice: 80,
            ),
            CreateInvoiceLineInput(
              productId: productId,
              quantity: 2,
              unitPrice: 80,
            ),
          ],
          discount: 0,
          paymentStatus: PaymentStatus.paid,
          paidAmount: 320,
        ),
        throwsA(isA<InvoicesDataException>()),
      );

      final product = await db.productsDao.getById(productId);
      expect(product!.quantity, 3);
      expect(await db.select(db.invoices).get(), isEmpty);
      expect(await db.select(db.stockMovements).get(), isEmpty);
    },
  );

  test(
    'voiding sale and purchase invoices reverses stock and logs void movement',
    () async {
      final productId = await seedProduct(
        name: 'تيل فرامل أمامي',
        quantity: 10,
      );

      final saleRow = await dataSource.createInvoiceAtomically(
        type: InvoiceType.sale,
        partyId: null,
        items: [
          CreateInvoiceLineInput(
            productId: productId,
            quantity: 3,
            unitPrice: 200,
          ),
        ],
        discount: 0,
        paymentStatus: PaymentStatus.paid,
        paidAmount: 600,
      );
      expect((await db.productsDao.getById(productId))!.quantity, 7);

      await dataSource.voidInvoiceAtomically(saleRow.invoice.id);
      expect((await db.productsDao.getById(productId))!.quantity, 10);
      expect(
        (await db.invoicesDao.getById(saleRow.invoice.id))!.isVoided,
        isTrue,
      );

      await expectLater(
        () => dataSource.voidInvoiceAtomically(saleRow.invoice.id),
        throwsA(isA<InvoicesDataException>()),
      );

      final purchaseRow = await dataSource.createInvoiceAtomically(
        type: InvoiceType.purchase,
        partyId: null,
        items: [
          CreateInvoiceLineInput(
            productId: productId,
            quantity: 4,
            unitPrice: 120,
          ),
        ],
        discount: 0,
        paymentStatus: PaymentStatus.paid,
        paidAmount: 480,
      );
      expect((await db.productsDao.getById(productId))!.quantity, 14);

      await dataSource.voidInvoiceAtomically(purchaseRow.invoice.id);
      expect((await db.productsDao.getById(productId))!.quantity, 10);

      final voidMovements = (await db.select(db.stockMovements).get())
          .where((m) => m.type == StockMovementType.voidMovement)
          .toList();
      expect(voidMovements.length, 2);
      expect(voidMovements.every((m) => m.type.dbValue == 'void'), isTrue);

      final saleVoid = voidMovements.firstWhere(
        (m) => m.referenceId == saleRow.invoice.id,
      );
      expect(saleVoid.quantityDelta, 3);

      final purchaseVoid = voidMovements.firstWhere(
        (m) => m.referenceId == purchaseRow.invoice.id,
      );
      expect(purchaseVoid.quantityDelta, -4);
    },
  );
}
