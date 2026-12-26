import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';

/// Parses an optional date range filter from `go_router` query parameters.
DateRangeFilter parseDateRangeFilter(Map<String, String> query) {
  final presetName = query['preset'];
  if (presetName == null || presetName == DateRangePreset.all.name) {
    return DateRangeFilter.all;
  }
  if (presetName == DateRangePreset.week.name) {
    return DateRangeFilter.thisWeek();
  }
  if (presetName == DateRangePreset.month.name) {
    return DateRangeFilter.thisMonth();
  }
  if (presetName == DateRangePreset.custom.name) {
    final start = DateTime.tryParse(query['start'] ?? '');
    final end = DateTime.tryParse(query['end'] ?? '');
    if (start != null && end != null && !end.isBefore(start)) {
      return DateRangeFilter.custom(DateTimeRange(start: start, end: end));
    }
  }
  return DateRangeFilter.all;
}
