// --- File: features/common/utils/date_formatter.dart ---

import 'package:intl/intl.dart';

/// Formats a DateTime object into a user-friendly string for group headers.
///
/// Returns "Today", "Yesterday", or a formatted date string like "Friday, November 21".
String formatGroupHeaderDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final dateToCompare = DateTime(date.year, date.month, date.day);

  if (dateToCompare == today) {
    return 'Today';
  } else if (dateToCompare == yesterday) {
    return 'Yesterday';
  } else {
    // Using EEEE, MMMM d format for a full, readable date (e.g., "Friday, November 21")
    return DateFormat.yMMMMd().format(date);
  }
}
