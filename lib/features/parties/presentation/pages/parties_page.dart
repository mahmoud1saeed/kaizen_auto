import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_enums.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_cubit.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_state.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/parties_content_sliver.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/parties_list_header.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_form_dialog.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/record_payment_sheet.dart';

/// Main Accounts (`الحسابات`) ledger screen matching `kaizen_auto_5`.
class PartiesPage extends StatefulWidget {
  const PartiesPage({super.key});

  @override
  State<PartiesPage> createState() => _PartiesPageState();
}

class _PartiesPageState extends State<PartiesPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddPartyDialog(LedgerPartyType activeType) async {
    final cubit = context.read<PartiesListCubit>();
    final saved = await showPartyFormDialog(
      context: context,
      initialType: activeType,
      onSubmit: cubit.addParty,
    );
    if (!mounted || !saved) return;
    _showSnack('تم إضافة الحساب بنجاح');
  }

  Future<void> _openQuickSettleSheet(PartyEntity party) async {
    final cubit = context.read<PartiesListCubit>();
    final openInvoices = await cubit.getOpenInvoices(party.id);
    if (!mounted) return;
    if (openInvoices.isEmpty) {
      _showSnack('لا توجد فواتير مفتوحة مستحقة لهذا الحساب', isError: true);
      return;
    }

    final saved = await showRecordPaymentSheet(
      context: context,
      party: party,
      openInvoices: openInvoices,
      onSubmit: cubit.recordPayment,
    );
    if (!mounted || !saved) return;
    _showSnack('تم تسجيل دفعة السداد بنجاح');
  }

  void _openPartyDetails(PartyEntity party, DateRangeFilter filter) {
    final queryParams = <String, String>{};
    if (!filter.isAll) {
      queryParams['preset'] = filter.preset.name;
      if (filter.startDate != null) {
        queryParams['start'] = filter.startDate!.toIso8601String();
      }
      if (filter.endDate != null) {
        queryParams['end'] = filter.endDate!.toIso8601String();
      }
    }

    context.pushNamed(
      AppRoutes.partyDetailsName,
      pathParameters: {'id': party.id.toString()},
      queryParameters: queryParams,
    );
  }

  void _clearSearch(PartiesListCubit cubit) {
    _searchController.clear();
    cubit.clearSearch();
  }

  void _showSnack(String message, {bool isError = false}) {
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
    return BlocBuilder<PartiesListCubit, PartiesListState>(
      builder: (context, state) {
        final cubit = context.read<PartiesListCubit>();

        return Scaffold(
          appBar: AppBar(
            titleSpacing: AppSpacing.pageMargin,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.deepSlateNavy,
                    borderRadius: AppRadii.cardMd,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 20,
                    color: AppColors.crispWhite,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                const Text('الحسابات'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: AppSpacing.pageMargin,
                ),
                child: IconButton(
                  onPressed: () => _openAddPartyDialog(state.activeType),
                  tooltip: 'إضافة طرف',
                  icon: const Icon(Icons.person_add_outlined, size: 20),
                ),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              PartiesListHeader(
                activeType: state.activeType,
                dateFilter: state.dateFilter,
                totalRemainingBalance: state.totalRemainingBalance,
                hasSearchQuery: state.hasSearchQuery,
                searchController: _searchController,
                onTypeSelected: cubit.setActiveType,
                onDateFilterChanged: cubit.setDateFilter,
                onSearchChanged: cubit.setSearchQuery,
                onClearSearch: () => _clearSearch(cubit),
              ),
              PartiesContentSliver(
                state: state,
                filteredParties: state.filteredParties,
                onRetry: cubit.retry,
                onClearSearch: () => _clearSearch(cubit),
                onAddParty: () => _openAddPartyDialog(state.activeType),
                onOpenDetails: (party) =>
                    _openPartyDetails(party, state.dateFilter),
                onSettlePayment: _openQuickSettleSheet,
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }
}
