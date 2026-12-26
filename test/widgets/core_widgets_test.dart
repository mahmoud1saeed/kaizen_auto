import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/auth/presentation/widgets/pin_keypad.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_card.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/payment_status_section.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('DateRangeFilterBar emits expected range for preset taps', (
    tester,
  ) async {
    final changes = <DateRangeFilter>[];
    await tester.pumpWidget(
      _wrap(
        DateRangeFilterBar(value: DateRangeFilter.all, onChanged: changes.add),
      ),
    );

    await tester.tap(find.text('الكل'));
    await tester.tap(find.text('هذا الأسبوع'));
    await tester.tap(find.text('هذا الشهر'));

    expect(changes, hasLength(3));
    expect(changes[0], DateRangeFilter.all);
    final week = changes[1];
    final expectedWeek = DateRangeFilter.thisWeek();
    expect(week.preset, DateRangePreset.week);
    expect(week.startDate, expectedWeek.startDate);
    expect(week.endDate, expectedWeek.endDate);
    final month = changes[2];
    final expectedMonth = DateRangeFilter.thisMonth();
    expect(month.preset, DateRangePreset.month);
    expect(month.startDate, expectedMonth.startDate);
    expect(month.endDate, expectedMonth.endDate);
  });

  testWidgets('PaymentStatusSection toggles paid input and remaining badge', (
    tester,
  ) async {
    var status = InvoicePaymentStatus.paid;
    double? lastPaidInput;
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => PaymentStatusSection(
            selectedStatus: status,
            paidAmountController: controller,
            remainingAmount: 250,
            onStatusChanged: (next) => setState(() => status = next),
            onPaidAmountChanged: (val) => lastPaidInput = val,
          ),
        ),
      ),
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('المتبقي:'), findsNothing);

    await tester.tap(find.text(InvoicePaymentStatus.partial.arabicLabel));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('المتبقي: 250 ج.م'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '150');
    expect(lastPaidInput, 150);

    await tester.tap(find.text(InvoicePaymentStatus.credit.arabicLabel));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('المتبقي:'), findsNothing);

    await tester.tap(find.text(InvoicePaymentStatus.paid.arabicLabel));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('المتبقي:'), findsNothing);
  });

  testWidgets('PinKeypad invokes digit and backspace callbacks accurately', (
    tester,
  ) async {
    final digits = <String>[];
    var backspaces = 0;

    await tester.pumpWidget(
      _wrap(
        PinKeypad(
          onDigitPressed: digits.add,
          onBackspacePressed: () => backspaces++,
        ),
      ),
    );

    for (final digit in const ['1', '4', '7', '0']) {
      await tester.tap(find.text(digit));
    }
    await tester.tap(find.byIcon(Icons.backspace_outlined));

    expect(digits, const ['1', '4', '7', '0']);
    expect(backspaces, 1);

    await tester.pumpWidget(
      _wrap(
        PinKeypad(
          enabled: false,
          onDigitPressed: digits.add,
          onBackspacePressed: () => backspaces++,
        ),
      ),
    );
    await tester.tap(find.text('5'));
    await tester.tap(find.byIcon(Icons.backspace_outlined));

    expect(digits, hasLength(4));
    expect(backspaces, 1);
  });

  testWidgets('ProductCard shows low-stock styling and fires +/- callbacks', (
    tester,
  ) async {
    var decreases = 0;
    var increases = 0;
    final lowStockProduct = ProductEntity(
      id: 1,
      categoryId: 1,
      name: 'زيت محرك 5W-30',
      quantity: 2,
      minStock: 5,
      sellPrice: 450,
      isArchived: false,
      updatedAt: DateTime(2026, 12, 1),
    );

    await tester.pumpWidget(
      _wrap(
        ProductCard(
          product: lowStockProduct,
          categoryName: 'زيوت',
          onTap: () {},
          onDecrease: () => decreases++,
          onIncrease: () => increases++,
        ),
      ),
    );

    final badgeFinder = find.text('2 قطعة');
    final badgeText = tester.widget<Text>(badgeFinder);
    final badgeBox = tester.widget<Container>(
      find.ancestor(of: badgeFinder, matching: find.byType(Container)).first,
    );
    expect(badgeText.style?.color, AppColors.crimsonText);
    expect(
      (badgeBox.decoration as BoxDecoration?)?.color,
      AppColors.crimsonTint,
    );

    await tester.tap(find.byIcon(Icons.remove));
    await tester.tap(find.byIcon(Icons.add));

    expect(decreases, 1);
    expect(increases, 1);
  });
}
