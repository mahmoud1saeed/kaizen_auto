import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_state.dart';
import 'package:kaizen_auto/features/parties/presentation/widgets/party_card.dart';

/// Sliver displaying loading, error, empty, or filtered party cards list.
class PartiesContentSliver extends StatelessWidget {
  const PartiesContentSliver({
    required this.state,
    required this.filteredParties,
    required this.onRetry,
    required this.onClearSearch,
    required this.onAddParty,
    required this.onOpenDetails,
    required this.onSettlePayment,
    super.key,
  });

  final PartiesListState state;
  final List<PartyLedgerSummary> filteredParties;
  final VoidCallback onRetry;
  final VoidCallback onClearSearch;
  final VoidCallback onAddParty;
  final ValueChanged<PartyEntity> onOpenDetails;
  final ValueChanged<PartyEntity> onSettlePayment;

  @override
  Widget build(BuildContext context) {
    if (state.status == PartiesListStatus.loading && state.parties.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.status == PartiesListStatus.error && state.parties.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _FeedbackView(
          icon: Icons.error_outline,
          iconColor: AppColors.crimson,
          title: state.errorMessage ?? 'حدث خطأ أثناء تحميل الحسابات',
          actionLabel: 'إعادة المحاولة',
          onAction: onRetry,
        ),
      );
    }

    if (filteredParties.isEmpty) {
      final isSearching = state.hasSearchQuery;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _FeedbackView(
          icon: isSearching ? Icons.search_off_outlined : Icons.people_outline,
          title: isSearching
              ? 'لا توجد نتائج مطابقة للبحث'
              : 'لا يوجد ${state.activeType.pluralArabicLabel} مسجلون بعد',
          subtitle: isSearching
              ? 'جرّب البحث باسم آخر أو رقم هاتف مختلف'
              : 'أضف حساباً جديداً لمتابعة الفواتير والأرصدة والدفعات',
          actionLabel: isSearching ? 'مسح البحث' : 'إضافة حساب',
          onAction: isSearching ? onClearSearch : onAddParty,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin),
      sliver: SliverList.separated(
        itemCount: filteredParties.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterSm),
        itemBuilder: (context, index) {
          final item = filteredParties[index];
          return PartyCard(
            summary: item,
            onTap: () => onOpenDetails(item.party),
            onSettlePayment: () => onSettlePayment(item.party),
          );
        },
      ),
    );
  }
}

class _FeedbackView extends StatelessWidget {
  const _FeedbackView({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.subtitle,
    this.iconColor = AppColors.onSurfaceVariant,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.section),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 28, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.gutterLg),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
