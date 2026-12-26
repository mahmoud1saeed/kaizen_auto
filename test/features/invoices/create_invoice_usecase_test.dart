import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';
import 'package:kaizen_auto/features/invoices/domain/repositories/invoices_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_invoice_usecase.dart';

class _FakeRepo implements InvoicesRepository {
  CreateInvoiceInput? lastInput;
  Object? errorToThrow;

  @override
  Future<InvoiceEntity> createInvoice(CreateInvoiceInput input) async {
    if (errorToThrow != null) throw errorToThrow!;
    lastInput = input;
    final sub = input.items.fold<double>(
      0,
      (s, i) => s + i.quantity * i.unitPrice,
    );
    final total = sub - input.discount;
    return InvoiceEntity(
      id: 1,
      invoiceNumber: 'INV-0001',
      type: input.type,
      partyId: input.partyId,
      partyName: input.partyId == null ? null : 'عميل اختبار',
      subtotal: sub,
      discount: input.discount,
      total: total,
      paidAmount: input.paidAmount,
      remainingAmount: total - input.paidAmount,
      paymentStatus: input.paymentStatus,
      isVoided: false,
      createdAt: DateTime(2026, 12, 26),
    );
  }

  @override
  Future<InvoicePartyOption> createParty(CreatePartyInput input) =>
      throw UnimplementedError();
  @override
  Future<void> voidInvoice(int id) => throw UnimplementedError();
  @override
  Stream<List<InvoiceProductOption>> watchActiveProducts() =>
      const Stream.empty();
  @override
  Stream<InvoiceDetailsEntity?> watchInvoiceDetails(int id) =>
      const Stream.empty();
  @override
  Stream<List<InvoiceEntity>> watchInvoices() => const Stream.empty();
  @override
  Stream<List<InvoicePartyOption>> watchParties(InvoicePartyType type) =>
      const Stream.empty();
}

CreateInvoiceInput _input({
  InvoiceDirection type = InvoiceDirection.sale,
  int? partyId = 1,
  List<CreateInvoiceLineInput>? items,
  double discount = 0,
  InvoicePaymentStatus status = InvoicePaymentStatus.paid,
  double paid = 0,
}) => CreateInvoiceInput(
  type: type,
  partyId: partyId,
  items:
      items ??
      const [CreateInvoiceLineInput(productId: 1, quantity: 2, unitPrice: 100)],
  discount: discount,
  paymentStatus: status,
  paidAmount: paid,
);

String _err(InvoiceResult<InvoiceEntity> r) =>
    (r as InvoiceError<InvoiceEntity>).failure.message;

InvoiceEntity _ok(InvoiceResult<InvoiceEntity> r) =>
    (r as InvoiceSuccess<InvoiceEntity>).value;

void main() {
  late _FakeRepo repo;
  late CreateInvoiceUseCase useCase;

  setUp(() {
    repo = _FakeRepo();
    useCase = CreateInvoiceUseCase(repository: repo);
  });

  group('CreateInvoiceUseCase validation', () {
    test('rejects empty items', () async {
      final res = await useCase(_input(items: const []));
      expect(res, isA<InvoiceError<InvoiceEntity>>());
      expect(repo.lastInput, isNull);
    });

    test('rejects zero and negative quantity', () async {
      const zero = [
        CreateInvoiceLineInput(productId: 1, quantity: 0, unitPrice: 50),
      ];
      const neg = [
        CreateInvoiceLineInput(productId: 1, quantity: -2, unitPrice: 50),
      ];
      expect(
        await useCase(_input(items: zero)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
      expect(
        await useCase(_input(items: neg)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
    });

    test('rejects negative unit price', () async {
      const negPrice = [
        CreateInvoiceLineInput(productId: 1, quantity: 1, unitPrice: -10),
      ];
      expect(
        await useCase(_input(items: negPrice)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
    });

    test(
      'rejects negative discount, discount > subtotal, and total == 0',
      () async {
        expect(
          await useCase(_input(discount: -5)),
          isA<InvoiceError<InvoiceEntity>>(),
        );
        expect(
          await useCase(_input(discount: 250)),
          isA<InvoiceError<InvoiceEntity>>(),
        );
        expect(
          await useCase(_input(discount: 200)),
          isA<InvoiceError<InvoiceEntity>>(),
        );
      },
    );
  });

  group('CreateInvoiceUseCase payment modes', () {
    test('paid allows null party and normalizes remaining == 0', () async {
      final inv = _ok(
        await useCase(_input(partyId: null, paid: 50, discount: 20)),
      );
      expect(inv.partyId, isNull);
      expect(inv.total, 180);
      expect(inv.paidAmount, 180);
      expect(inv.remainingAmount, 0);
    });

    test('partial requires party and 0 < paid < total', () async {
      const s = InvoicePaymentStatus.partial;
      expect(
        _err(await useCase(_input(partyId: null, status: s, paid: 50))),
        contains('العميل'),
      );
      expect(
        _err(
          await useCase(
            _input(
              type: InvoiceDirection.purchase,
              partyId: null,
              status: s,
              paid: 50,
            ),
          ),
        ),
        contains('المورد'),
      );
      expect(
        await useCase(_input(status: s, paid: 0)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
      expect(
        await useCase(_input(status: s, paid: 200)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
      final inv = _ok(await useCase(_input(status: s, paid: 75)));
      expect(inv.paidAmount, 75);
      expect(inv.remainingAmount, 125);
    });

    test('credit requires party and normalizes paid == 0', () async {
      const s = InvoicePaymentStatus.credit;
      expect(
        await useCase(_input(partyId: null, status: s)),
        isA<InvoiceError<InvoiceEntity>>(),
      );
      final inv = _ok(await useCase(_input(status: s, paid: 90)));
      expect(inv.paidAmount, 0);
      expect(inv.remainingAmount, 200);
    });

    test('maps InvoiceFailure and unexpected errors', () async {
      repo.errorToThrow = const InvoiceFailure('مخزون غير كافٍ');
      expect(_err(await useCase(_input())), 'مخزون غير كافٍ');
      repo.errorToThrow = StateError('boom');
      expect(await useCase(_input()), isA<InvoiceError<InvoiceEntity>>());
    });
  });
}
