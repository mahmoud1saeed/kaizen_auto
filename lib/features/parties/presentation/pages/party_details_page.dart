import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/date_range_filter_bar.dart';
import '../../domain/entities/party_entity.dart';
import '../controllers/party_details/party_details_cubit.dart';
import '../controllers/party_details/party_details_state.dart';
import '../utils/parties_formatters.dart';
import '../widgets/parties_segmented_tabs.dart';
import '../widgets/party_form_dialog.dart';
import '../widgets/party_invoice_card.dart';
import '../widgets/party_payment_card.dart';
import '../widgets/party_summary_banner.dart';
import '../widgets/record_payment_sheet.dart';

/// Party ledger details screen showing balance, linked invoices, and payments.
class PartyDetailsPage extends StatelessWidget {
  const PartyDetailsPage({super.key});

  Future<void> _openEditDialog(BuildContext context, PartyEntity party) async {
    final cubit = context.read<PartyDetailsCubit>();
    final saved = await showPartyFormDialog(
      context: context,
      initialType: party.type,
      existingParty: party,
      onSubmit: cubit.updateParty,
    );
    if (!context.mounted || !saved) return;
    _showSnack(context, 'تم تحديث بيانات الحساب');
  }

  Future<void> _openSettleSheet(
    BuildContext context,
    PartyDetailsEntity details, {
    PartyInvoiceSummary? invoice,
  }) async {
    if (!details.hasOpenInvoices) return;
    final cubit = context.read<PartyDetailsCubit>();
    final saved = await showRecordPaymentSheet(
      context: context,
      party: details.party,
      openInvoices: details.openInvoices,
      initialInvoice: invoice,
      onSubmit: cubit.recordPayment,
    );
    if (!context.mounted || !saved) return;
    _showSnack(context, 'تم تسجيل دفعة السداد بنجاح');
  }

  void _openInvoiceDetails(BuildContext context, int invoiceId) {
    context.pushNamed(
      AppRoutes.invoiceDetailsName,
      pathParameters: {'id': invoiceId.toString()},
    );
  }

  void _showSnack(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.crimson : AppColors.deepSlateNavy,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PartyDetailsCubit, PartyDetailsState>(
      builder: (context, state) {
        final cubit = context.read<PartyDetailsCubit>();
        final details = state.details;

        return Scaffold(
          appBar: AppBar(
            title: details == null
                ? const Text('تفاصيل الحساب')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details.party.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        details.party.type.arabicLabel,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
            actions: [
              if (details != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AppSpacing.pageMargin,
                  ),
                  child: IconButton(
                    onPressed: () => _openEditDialog(context, details.party),
                    tooltip: 'تعديل الحساب',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ),
            ],
          ),
          body: _buildBody(context, state, cubit),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    PartyDetailsState state,
    PartyDetailsCubit cubit,
  ) {
    if (state.status == PartyDetailsStatus.loading && state.details == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == PartyDetailsStatus.notFound) {
      return _CenteredMessage(
        icon: Icons.person_off_outlined,
        title: 'لم يتم العثور على هذا الحساب',
        actionLabel: 'العودة',
        onAction: () => context.pop(),
      );
    }

    if (state.status == PartyDetailsStatus.error && state.details == null) {
      return _CenteredMessage(
        icon: Icons.error_outline,
        iconColor: AppColors.crimson,
        title: state.errorMessage ?? 'تعذر تحميل تفاصيل الحساب',
        actionLabel: 'إعادة المحاولة',
        onAction: cubit.retry,
      );
    }

    final details = state.details;
    if (details == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final phone = details.party.phone?.trim();
    final notes = details.party.notes?.trim();
    final hasContactCard =
        (phone != null && phone.isNotEmpty) ||
        (notes != null && notes.isNotEmpty);

    return CustomScrollView(
      slivers: [
        SliverPadding(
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
                    child: _PartyInfoCard(phone: phone, notes: notes),
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                ],
                DateRangeFilterBar(
                  value: state.dateFilter,
                  onChanged: cubit.setDateFilter,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageMargin,
                  ),
                  child: PartySummaryBanner(
                    title: details.party.type.detailsBalanceTitle,
                    periodCaption: state.dateFilter.periodCaption,
                    amount: details.periodRemainingBalance,
                    icon: details.periodRemainingBalance <= 0.009
                        ? Icons.verified_outlined
                        : Icons.account_balance_wallet_outlined,
                    footer: _BannerFooter(
                      totalBilled: details.periodTotalBilled,
                      totalPaid: details.periodTotalPaid,
                      canSettle: details.hasOpenInvoices,
                      onSettle: () => _openSettleSheet(context, details),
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
                    selectedValue: state.activeSection,
                    onSelected: cubit.setActiveSection,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.activeSection == PartyDetailsSection.invoices)
          ..._buildInvoicesSlivers(context, details)
        else
          ..._buildPaymentsSlivers(details),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  List<Widget> _buildInvoicesSlivers(
    BuildContext context,
    PartyDetailsEntity details,
  ) {
    if (details.invoices.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _CenteredMessage(
            icon: Icons.receipt_long_outlined,
            title: 'لا توجد فواتير في هذه الفترة',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        sliver: SliverList.separated(
          itemCount: details.invoices.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.gutterSm),
          itemBuilder: (context, index) {
            final invoice = details.invoices[index];
            return PartyInvoiceCard(
              invoice: invoice,
              onTap: () => _openInvoiceDetails(context, invoice.id),
              onSettle: () =>
                  _openSettleSheet(context, details, invoice: invoice),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildPaymentsSlivers(PartyDetailsEntity details) {
    if (details.payments.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _CenteredMessage(
            icon: Icons.payments_outlined,
            title: 'لا توجد دفعات مسجلة في هذه الفترة',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
        sliver: SliverList.separated(
          itemCount: details.payments.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.gutterSm),
          itemBuilder: (context, index) =>
              PartyPaymentCard(payment: details.payments[index]),
        ),
      ),
    ];
  }
}

class _PartyInfoCard extends StatelessWidget {
  const _PartyInfoCard({this.phone, this.notes});

  final String? phone;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (phone != null && phone!.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.phone_outlined,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Text(
                  phone!,
                  style: AppTypography.monoSmall.copyWith(
                    color: AppColors.deepSlateNavy,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          if (phone != null &&
              phone!.isNotEmpty &&
              notes != null &&
              notes!.isNotEmpty)
            const SizedBox(height: AppSpacing.gutterSm),
          if (notes != null && notes!.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.notes_outlined,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    notes!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _BannerFooter extends StatelessWidget {
  const _BannerFooter({
    required this.totalBilled,
    required this.totalPaid,
    required this.canSettle,
    required this.onSettle,
  });

  final double totalBilled;
  final double totalPaid;
  final bool canSettle;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(color: AppColors.crispWhite.withValues(alpha: 0.14)),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                label: 'إجمالي الفواتير',
                value: PartiesFormatters.formatCurrency(totalBilled),
              ),
            ),
            Expanded(
              child: _MiniStat(
                label: 'إجمالي المدفوع',
                value: PartiesFormatters.formatCurrency(totalPaid),
              ),
            ),
          ],
        ),
        if (canSettle) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          FilledButton.icon(
            onPressed: onSettle,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.automotiveAmber,
              foregroundColor: AppColors.crispWhite,
              textStyle: theme.textTheme.labelLarge,
            ),
            icon: const Icon(Icons.payments_outlined, size: 18),
            label: const Text('تسجيل دفعة سداد'),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.crispWhite.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.crispWhite,
            fontFeatures: AppTypography.tabularFeatures,
          ),
        ),
      ],
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.iconColor = AppColors.onSurfaceVariant,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.section),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: iconColor),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
