import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Preset options supported by [DateRangeFilterBar].
enum DateRangePreset { all, week, month, custom }

/// Immutable active date range selection shared across ledger and report screens.
class DateRangeFilter {
  const DateRangeFilter({
    this.preset = DateRangePreset.all,
    this.startDate,
    this.endDate,
  });

  /// Default all-time filter with no date bounds.
  static const DateRangeFilter all = DateRangeFilter();

  final DateRangePreset preset;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get isAll => preset == DateRangePreset.all;

  /// Creates the filter representing the last 7 calendar days inclusive.
  factory DateRangeFilter.thisWeek([DateTime? now]) {
    final today = now ?? DateTime.now();
    final end = _endOfDay(today);
    final start = _startOfDay(today.subtract(const Duration(days: 6)));
    return DateRangeFilter(
      preset: DateRangePreset.week,
      startDate: start,
      endDate: end,
    );
  }

  /// Creates the filter spanning the full current calendar month.
  factory DateRangeFilter.thisMonth([DateTime? now]) {
    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, 1);
    final end = _endOfDay(DateTime(today.year, today.month + 1, 0));
    return DateRangeFilter(
      preset: DateRangePreset.month,
      startDate: start,
      endDate: end,
    );
  }

  /// Creates a custom inclusive filter spanning [range.start] through [range.end].
  factory DateRangeFilter.custom(DateTimeRange range) => DateRangeFilter(
    preset: DateRangePreset.custom,
    startDate: _startOfDay(range.start),
    endDate: _endOfDay(range.end),
  );

  /// Arabic caption describing the active period (used in summary banners).
  String get periodCaption {
    switch (preset) {
      case DateRangePreset.all:
        return 'جميع الفترات';
      case DateRangePreset.week:
        return 'آخر 7 أيام';
      case DateRangePreset.month:
        final start = startDate;
        final end = endDate;
        if (start == null || end == null) return 'هذا الشهر';
        final monthName = _arabicMonthName(start.month);
        return '${start.day} $monthName - ${end.day} $monthName';
      case DateRangePreset.custom:
        return customRangeLabel ?? 'فترة مخصصة';
    }
  }

  /// Compact `dd/MM - dd/MM` label when a custom range is selected.
  String? get customRangeLabel {
    final start = startDate;
    final end = endDate;
    if (preset != DateRangePreset.custom || start == null || end == null) {
      return null;
    }
    return '${_formatDayMonth(start)} - ${_formatDayMonth(end)}';
  }

  static DateTime _startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime _endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  static String _formatDayMonth(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m';
  }

  static String _arabicMonthName(int month) => const [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ][month - 1];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRangeFilter &&
          preset == other.preset &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode => Object.hash(preset, startDate, endDate);
}

/// Reusable horizontal RTL date filter chip bar matching `kaizen_auto_5`.
class DateRangeFilterBar extends StatelessWidget {
  const DateRangeFilterBar({
    required this.value,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.pageMargin,
    ),
    super.key,
  });

  final DateRangeFilter value;
  final ValueChanged<DateRangeFilter> onChanged;
  final EdgeInsetsGeometry padding;

  Future<void> _pickCustomRange(BuildContext context) async {
    final now = DateTime.now();
    final initialRange = value.startDate != null && value.endDate != null
        ? DateTimeRange(start: value.startDate!, end: value.endDate!)
        : DateTimeRange(
            start: now.subtract(const Duration(days: 6)),
            end: now,
          );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2, 12, 31),
      initialDateRange: initialRange,
      helpText: 'اختر الفترة الزمنية',
      cancelText: 'إلغاء',
      confirmText: 'تطبيق',
      saveText: 'تطبيق',
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.deepSlateNavy,
              onPrimary: AppColors.crispWhite,
              secondary: AppColors.automotiveAmber,
              onSecondary: AppColors.crispWhite,
              surface: AppColors.crispWhite,
              onSurface: AppColors.deepSlateNavy,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      onChanged(DateRangeFilter.custom(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final customLabel = value.customRangeLabel;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          _FilterChipButton(
            label: 'الكل',
            selected: value.preset == DateRangePreset.all,
            onTap: () => onChanged(DateRangeFilter.all),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          _FilterChipButton(
            label: 'هذا الأسبوع',
            selected: value.preset == DateRangePreset.week,
            onTap: () => onChanged(DateRangeFilter.thisWeek()),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          _FilterChipButton(
            label: 'هذا الشهر',
            selected: value.preset == DateRangePreset.month,
            onTap: () => onChanged(DateRangeFilter.thisMonth()),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          _FilterChipButton(
            label: customLabel ?? 'فترة مخصصة',
            icon: Icons.calendar_today_outlined,
            forceLtrText: customLabel != null,
            selected: value.preset == DateRangePreset.custom,
            onTap: () => _pickCustomRange(context),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.forceLtrText = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool forceLtrText;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? AppColors.automotiveAmber
        : AppColors.crispWhite;
    final borderColor = selected
        ? AppColors.automotiveAmber
        : AppColors.cardBorder;
    final fgColor = selected
        ? AppColors.crispWhite
        : AppColors.onSurfaceVariant;

    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: fgColor,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
    );

    return Material(
      color: bgColor,
      shape: StadiumBorder(side: BorderSide(color: borderColor, width: 1)),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fgColor),
                const SizedBox(width: AppSpacing.gutterXs),
              ],
              Text(
                label,
                style: labelStyle,
                textDirection: forceLtrText ? TextDirection.ltr : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
