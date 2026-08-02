import 'package:intl/intl.dart';
import '../enums/recurrence_period.dart';

class AppDateUtils {
  static final DateFormat _displayFull  = DateFormat('MMM d, y');
  static final DateFormat _displayShort = DateFormat('MMM d');
  static final DateFormat _isoDate      = DateFormat('yyyy-MM-dd');

  static String formatFull(DateTime date)  => _displayFull.format(date);
  static String formatShort(DateTime date) => _displayShort.format(date);
  static String toIso(DateTime date)       => _isoDate.format(date);
  static DateTime fromIso(String s)        => DateTime.parse(s);

  static DateTimeRange rangeFor(RecurrencePeriod period, {DateTime? anchor}) {
    final now = anchor ?? DateTime.now();
    switch (period) {
      case RecurrencePeriod.daily:
        final start = DateTime(now.year, now.month, now.day);
        return DateTimeRange(start: start, end: start.add(const Duration(days: 1)));
      case RecurrencePeriod.weekly:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final s = DateTime(start.year, start.month, start.day);
        return DateTimeRange(start: s, end: s.add(const Duration(days: 7)));
      case RecurrencePeriod.monthly:
        final start = DateTime(now.year, now.month, 1);
        final end   = DateTime(now.year, now.month + 1, 1);
        return DateTimeRange(start: start, end: end);
      case RecurrencePeriod.annual:
        final start = DateTime(now.year, 1, 1);
        final end   = DateTime(now.year + 1, 1, 1);
        return DateTimeRange(start: start, end: end);
    }
  }

  static String periodLabel(RecurrencePeriod period, {DateTime? anchor}) {
    final now = anchor ?? DateTime.now();
    switch (period) {
      case RecurrencePeriod.daily:
        return _displayFull.format(now);
      case RecurrencePeriod.weekly:
        final range = rangeFor(period, anchor: now);
        return '${_displayShort.format(range.start)} – ${_displayShort.format(range.end.subtract(const Duration(days: 1)))}';
      case RecurrencePeriod.monthly:
        return DateFormat('MMMM y').format(now);
      case RecurrencePeriod.annual:
        return DateFormat('y').format(now);
    }
  }
}

class DateTimeRange {
  final DateTime start;
  final DateTime end;
  const DateTimeRange({required this.start, required this.end});

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(end);
}
