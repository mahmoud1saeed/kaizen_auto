import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/party_details/party_details_state.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/parties_segmented_tabs.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_centered_message.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_details_header_widgets.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_invoice_card.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_payment_card.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_summary_banner.dart';

/// Top overview sliver containing contact info, date filter, summary banner,
/// and segmented section tabs for the Party Details screen.
class PartyDetailsOverviewSliver extends StatelessWidget {
  const PartyDetailsOverviewSliver({
    required this.details,
    required this.dateFilter,
    required this.activeSection,
    required this.onDateFilterChanged,
    required this.onSectionSelected,
    required this.onSettleAll,
    super.key,
  });

  final PartyDetailsEntity details;
  final DateRangeFilter dateFilter;
  final PartyDetailsSection activeSection;
  final ValueChanged<DateRangeFilter> onDateFilterChanged;
  final ValueChanged<PartyDetailsSection> onSectionSelected;
  final VoidCallback onSettleAll;

  @override
  Widget build(BuildContext context) {
    final phone = details.party.phone?.trim();
    final notes = details.party.notes?.trim();
    final hasContactCard =
        (phone != null && phone.isNotEmpty) ||
        (notes != null && notes.isNotEmpty);

    return SliverPadding(
      padding: const EdgeInsets.only(
        top: AppSpacing.gutterLg,
        bottom: AppSpacing.gutterLg,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasContactCard) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: PartyInfoCard(phone: phone, notes: notes),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
            ],
            DateRangeFilterBar(
              value: dateFilter,
              onChanged: onDateFilterChanged,
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: PartySummaryBanner(
                title: details.party.type.detailsBalanceTitle,
                periodCaption: dateFilter.periodCaption,
                amount: details.periodRemainingBalance,
                icon: details.periodRemainingBalance <= 0.009
                    ? Icons.verified_outlined
                    : Icons.account_balance_wallet_outlined,
                footer: PartyBannerFooter(
                  totalBilled: details.periodTotalBilled,
                  totalPaid: details.periodTotalPaid,
                  canSettle: details.hasOpenInvoices,
                  onSettle: onSettleAll,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
              ),
              child: PartiesSegmentedTabs<PartyDetailsSection>(
                firstValue: PartyDetailsSection.invoices,
                firstLabel: 'الفواتير (${details.invoices.length})',
                secondValue: PartyDetailsSection.payments,
                secondLabel: 'سجل الدفعات (${details.payments.length})',
                selectedValue: activeSection,
                onSelected: onSectionSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sliver displaying linked party invoices or an empty state message.
class PartyInvoicesSliver extends StatelessWidget {
  const PartyInvoicesSliver({
    required this.invoices,
    required this.onInvoiceTap,
    required this.onSettleInvoice,
    super.key,
  });

  final List<PartyInvoiceSummary> invoices;
  final ValueChanged<int> onInvoiceTap;
  final ValueChanged<PartyInvoiceSummary> onSettleInvoice;

  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: PartyCenteredMessage(
          icon: Icons.receipt_long_outlined,
          title: 'لا توجد فواتير في هذه الفترة',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      sliver: SliverList.separated(
        itemCount: invoices.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterSm),
        itemBuilder: (context, index) {
          final invoice = invoices[index];
          return PartyInvoiceCard(
            invoice: invoice,
            onTap: () => onInvoiceTap(invoice.id),
            onSettle: () => onSettleInvoice(invoice),
          );
        },
      ),
    );
  }
}

/// Sliver displaying linked party payments or an empty state message.
class PartyPaymentsSliver extends StatelessWidget {
  const PartyPaymentsSliver({required this.payments, super.key});

  final List<PartyPaymentEntity> payments;

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: PartyCenteredMessage(
          icon: Icons.payments_outlined,
          title: 'لا توجد دفعات مسجلة في هذه الفترة',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      sliver: SliverList.separated(
        itemCount: payments.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterSm),
        itemBuilder: (context, index) =>
            PartyPaymentCard(payment: payments[index]),
      ),
    );
  }
}
