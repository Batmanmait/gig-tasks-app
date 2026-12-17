import 'package:intl/intl.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class DueInfo {
  const DueInfo(this.label, this.isOverdue);
  final String label;
  final bool isOverdue;
}

/// Human friendly due date: "Today", "Tomorrow", "Overdue · 12 Dec", "20 Dec".
DueInfo describeDue(DateTime due, {required bool isCompleted, DateTime? now}) {
  final today = now ?? DateTime.now();
  // Compare as UTC dates so daylight saving changes can't shift the result.
  final dayDiff = DateTime.utc(due.year, due.month, due.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;
  final formatted = DateFormat('d MMM').format(due);

  if (dayDiff < 0 && !isCompleted) return DueInfo('Overdue \u00b7 $formatted', true);
  if (dayDiff == 0) return const DueInfo('Today', false);
  if (dayDiff == 1) return const DueInfo('Tomorrow', false);
  return DueInfo(formatted, false);
}
