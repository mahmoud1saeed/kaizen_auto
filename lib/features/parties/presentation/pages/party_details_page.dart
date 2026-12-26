import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/party_details/party_details_cubit.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/party_details/party_details_state.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_centered_message.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_details_slivers.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_form_dialog.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/record_payment_sheet.dart';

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
          backgroundColor: isError
              ? AppColors.crimson
              : AppColors.deepSlateNavy,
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
      return PartyCenteredMessage(
        icon: Icons.person_off_outlined,
        title: 'لم يتم العثور على هذا الحساب',
        actionLabel: 'العودة',
        onAction: () => context.pop(),
      );
    }

    if (state.status == PartyDetailsStatus.error && state.details == null) {
      return PartyCenteredMessage(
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

    return CustomScrollView(
      slivers: [
        PartyDetailsOverviewSliver(
          details: details,
          dateFilter: state.dateFilter,
          activeSection: state.activeSection,
          onDateFilterChanged: cubit.setDateFilter,
          onSectionSelected: cubit.setActiveSection,
          onSettleAll: () => _openSettleSheet(context, details),
        ),
        if (state.activeSection == PartyDetailsSection.invoices)
          PartyInvoicesSliver(
            invoices: details.invoices,
            onInvoiceTap: (id) => _openInvoiceDetails(context, id),
            onSettleInvoice: (invoice) =>
                _openSettleSheet(context, details, invoice: invoice),
          )
        else
          PartyPaymentsSliver(payments: details.payments),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
