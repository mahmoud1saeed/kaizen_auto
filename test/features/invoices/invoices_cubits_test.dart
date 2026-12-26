import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_delete_outcome.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/domain/repositories/invoices_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_invoice_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_party_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoice_products_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoices_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_parties_usecase.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoices_list/invoices_list_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoices_list/invoices_list_state.dart';

class _FakeRepo implements InvoicesRepository {
  final customers = StreamController<List<InvoicePartyOption>>.broadcast();
  final suppliers = StreamController<List<InvoicePartyOption>>.broadcast();
  final products = StreamController<List<InvoiceProductOption>>.broadcast();
  final invoices = StreamController<List<InvoiceEntity>>.broadcast();

  Future<void> dispose() => Future.wait([
    customers.close(),
    suppliers.close(),
    products.close(),
    invoices.close(),
  ]);

  @override
  Stream<List<InvoicePartyOption>> watchParties(InvoicePartyType type) =>
      type == InvoicePartyType.customer ? customers.stream : suppliers.stream;
  @override
  Stream<List<InvoiceProductOption>> watchActiveProducts() => products.stream;
  @override
  Stream<List<InvoiceEntity>> watchInvoices() => invoices.stream;
  @override
  Future<InvoiceEntity> createInvoice(CreateInvoiceInput input) =>
      throw UnimplementedError();
  @override
  Future<InvoicePartyOption> createParty(CreatePartyInput input) =>
      throw UnimplementedError();
  @override
  Future<void> voidInvoice(int id) => throw UnimplementedError();
  @override
  Stream<InvoiceDetailsEntity?> watchInvoiceDetails(int id) =>
      const Stream.empty();
}

class _FakeInventoryRepo implements InventoryRepository {
  @override
  Stream<List<CategoryEntity>> watchCategories() => const Stream.empty();
  @override
  Stream<List<ProductEntity>> watchActiveProducts() => const Stream.empty();
  @override
  Future<InventoryResult<int>> addCategory(String name) =>
      throw UnimplementedError();
  @override
  Future<InventoryResult<void>> renameCategory({
    required int id,
    required String name,
  }) => throw UnimplementedError();
  @override
  Future<InventoryResult<void>> deleteCategory(int id) =>
      throw UnimplementedError();
  @override
  Future<InventoryResult<int>> addProduct(ProductInput input) =>
      throw UnimplementedError();
  @override
  Future<InventoryResult<void>> updateProduct({
    required int id,
    required ProductInput input,
  }) => throw UnimplementedError();
  @override
  Future<InventoryResult<ProductDeleteOutcome>> deleteProduct(int id) =>
      throw UnimplementedError();
  @override
  Future<InventoryResult<void>> adjustStock({
    required int productId,
    required double delta,
    String? note,
  }) => throw UnimplementedError();
}

InvoiceEntity _inv(
  int id,
  String num,
  InvoiceDirection type,
  InvoicePaymentStatus status,
  double total,
  double rem, {
  String? party,
  bool voided = false,
}) => InvoiceEntity(
  id: id,
  invoiceNumber: num,
  type: type,
  partyId: party == null ? null : id,
  partyName: party,
  subtotal: total,
  discount: 0,
  total: total,
  paidAmount: total - rem,
  remainingAmount: rem,
  paymentStatus: status,
  isVoided: voided,
  createdAt: DateTime(2026, 12, 26),
);

void main() {
  const oil = InvoiceProductOption(
    id: 10,
    name: 'زيت 5W-30',
    quantity: 5,
    purchasePrice: 180,
    sellPrice: 250,
    minStock: 2,
  );
  const filter = InvoiceProductOption(
    id: 11,
    name: 'فلتر زيت',
    quantity: 10,
    purchasePrice: 40,
    sellPrice: 70,
    minStock: 2,
  );

  group('CreateInvoiceCubit', () {
    late _FakeRepo repo;
    late CreateInvoiceCubit cubit;

    setUp(() {
      repo = _FakeRepo();
      cubit = CreateInvoiceCubit(
        watchPartiesUseCase: WatchPartiesUseCase(repository: repo),
        watchProductsUseCase: WatchInvoiceProductsUseCase(repository: repo),
        createPartyUseCase: CreatePartyUseCase(repository: repo),
        createInvoiceUseCase: CreateInvoiceUseCase(repository: repo),
        inventoryRepository: _FakeInventoryRepo(),
      )..startWatching();
      repo.customers.add(const [
        InvoicePartyOption(
          id: 1,
          name: 'أحمد',
          phone: null,
          type: InvoicePartyType.customer,
        ),
      ]);
      repo.suppliers.add(const [
        InvoicePartyOption(
          id: 2,
          name: 'شركة النور',
          phone: null,
          type: InvoicePartyType.supplier,
        ),
      ]);
      repo.products.add(const [oil, filter]);
    });

    tearDown(() async {
      await cubit.close();
      await repo.dispose();
    });

    test('pre-fills sell/purchase prices and clears party on toggle', () async {
      await pumpEventQueue();
      cubit
        ..selectParty(1)
        ..addProduct(oil);
      expect(cubit.state.items.single.unitPrice, 250);
      expect(cubit.state.selectedParty?.name, 'أحمد');
      final rev = cubit.state.priceSyncRevision;
      cubit.setType(InvoiceDirection.sale);
      expect(cubit.state.priceSyncRevision, rev);
      expect(cubit.state.selectedPartyId, 1);
      cubit.setType(InvoiceDirection.purchase);
      expect(cubit.state.selectedPartyId, isNull);
      expect(cubit.state.availableParties.single.name, 'شركة النور');
      expect(cubit.state.items.single.unitPrice, 180);
      expect(cubit.state.priceSyncRevision, rev + 1);
      cubit.addProduct(filter);
      expect(cubit.state.items.last.unitPrice, 40);
    });

    test('updates subtotal, discount, total, and remaining live', () async {
      await pumpEventQueue();
      cubit
        ..addProduct(oil)
        ..addProduct(oil)
        ..stepItemQuantity(oil.id, -10)
        ..stepItemQuantity(oil.id, 1);
      expect(cubit.state.items.single.quantity, 2);
      expect(cubit.state.subtotal, 500);
      cubit
        ..setDiscount(-15)
        ..setDiscount(100);
      expect(cubit.state.discount, 100);
      expect(cubit.state.total, 400);
      expect(cubit.state.remainingAmount, 0);
      cubit
        ..setPaymentStatus(InvoicePaymentStatus.partial)
        ..setPaidAmount(-5);
      expect(cubit.state.paidAmount, 0);
      cubit.setPaidAmount(150);
      expect(cubit.state.remainingAmount, 250);
      cubit.setPaymentStatus(InvoicePaymentStatus.credit);
      expect(cubit.state.remainingAmount, 400);
      cubit.setDiscount(900);
      expect(cubit.state.total, 0);
      expect(cubit.state.remainingAmount, 0);
    });
  });

  group('InvoicesListCubit', () {
    late _FakeRepo repo;
    late InvoicesListCubit cubit;
    final sample = [
      _inv(
        1,
        'SAL-001',
        InvoiceDirection.sale,
        InvoicePaymentStatus.paid,
        300,
        0,
        party: 'أحمد',
      ),
      _inv(
        2,
        'SAL-002',
        InvoiceDirection.sale,
        InvoicePaymentStatus.partial,
        500,
        200,
        party: 'محمد',
      ),
      _inv(
        3,
        'SAL-003',
        InvoiceDirection.sale,
        InvoicePaymentStatus.partial,
        900,
        900,
        party: 'محمد',
        voided: true,
      ),
      _inv(
        4,
        'PUR-001',
        InvoiceDirection.purchase,
        InvoicePaymentStatus.credit,
        1000,
        1000,
        party: 'مورد الخليج',
      ),
      _inv(
        5,
        'SAL-004',
        InvoiceDirection.sale,
        InvoicePaymentStatus.paid,
        100,
        0,
      ),
    ];

    setUp(() {
      repo = _FakeRepo();
      cubit = InvoicesListCubit(
        watchInvoicesUseCase: WatchInvoicesUseCase(repository: repo),
      )..startWatching();
      repo.invoices.add(sample);
    });

    tearDown(() async {
      await cubit.close();
      await repo.dispose();
    });

    test(
      'filters by type, status, search, and excludes voided totals',
      () async {
        await pumpEventQueue();
        expect(cubit.state.filteredInvoices, hasLength(5));
        expect(cubit.state.activeFilteredCount, 4);
        expect(cubit.state.activeFilteredTotal, 1900);
        expect(cubit.state.activeFilteredRemaining, 1200);
        cubit.setTypeFilter(InvoiceTypeFilter.purchase);
        expect(cubit.state.filteredInvoices.map((i) => i.invoiceNumber), [
          'PUR-001',
        ]);
        cubit
          ..setTypeFilter(InvoiceTypeFilter.sale)
          ..setPaymentStatusFilter(InvoicePaymentStatus.partial);
        expect(cubit.state.filteredInvoices, hasLength(2));
        expect(cubit.state.activeFilteredCount, 1);
        expect(cubit.state.activeFilteredTotal, 500);
        expect(cubit.state.activeFilteredRemaining, 200);
        cubit.setPaymentStatusFilter(InvoicePaymentStatus.partial);
        expect(cubit.state.paymentStatusFilter, isNull);
        cubit.setSearchQuery('sal-004');
        expect(
          cubit.state.filteredInvoices.single.displayPartyName,
          'عميل نقدي',
        );
        cubit.setSearchQuery('عميل نقدي');
        expect(cubit.state.filteredInvoices.single.invoiceNumber, 'SAL-004');
        cubit.clearFilters();
        expect(cubit.state.hasActiveFilters, isFalse);
        expect(cubit.state.filteredInvoices, hasLength(5));
      },
    );
  });
}
