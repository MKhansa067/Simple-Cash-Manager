import 'package:drift/drift.dart';

class CyclePeriod {
  final DateTime start;
  final DateTime endExclusive;
  final String label;

  CyclePeriod({required this.start, required this.endExclusive, required this.label});

  static CyclePeriod forDate(DateTime date, int cycleStartDay) {
    int year = date.year;
    int month = date.month;
    int day = date.day;

    // Clamp cycleStartDay to valid days in month
    int effectiveStartDay = _clampDay(year, month, cycleStartDay);

    DateTime periodStart;
    DateTime periodEnd;

    if (day >= effectiveStartDay) {
      periodStart = DateTime(year, month, effectiveStartDay);
      int nextMonth = month == 12 ? 1 : month + 1;
      int nextYear = month == 12 ? year + 1 : year;
      int effectiveEndDay = _clampDay(nextYear, nextMonth, cycleStartDay);
      periodEnd = DateTime(nextYear, nextMonth, effectiveEndDay);
    } else {
      int prevMonth = month == 1 ? 12 : month - 1;
      int prevYear = month == 1 ? year - 1 : year;
      int effectivePrevDay = _clampDay(prevYear, prevMonth, cycleStartDay);
      periodStart = DateTime(prevYear, prevMonth, effectivePrevDay);
      periodEnd = DateTime(year, month, effectiveStartDay);
    }

    return CyclePeriod(
      start: periodStart,
      endExclusive: periodEnd,
      label: '${_formatDate(periodStart)} – ${_formatDate(periodEnd.subtract(const Duration(days: 1)))}',
    );
  }

  static int _clampDay(int year, int month, int day) {
    int lastDay = DateTime(year, month + 1, 0).day;
    return day > lastDay ? lastDay : day;
  }

  static String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  CyclePeriod previous() {
    // Step back by subtracting a few days from start and recalculating
    DateTime prevDate = start.subtract(const Duration(days: 1));
    return forDate(prevDate, start.day);
  }

  CyclePeriod next() {
    DateTime nextDate = endExclusive.add(const Duration(days: 1));
    return forDate(nextDate, start.day);
  }
}
