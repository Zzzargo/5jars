import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "Today", "Yesterday" or the date, in the user's time zone
String formatDay(DateTime utcDate) {
  final date = utcDate.toLocal();
  final now = DateTime.now();
  final yesterday = DateTime(now.year, now.month, now.day - 1);

  if (DateUtils.isSameDay(date, now)) return 'Today';
  if (DateUtils.isSameDay(date, yesterday)) return 'Yesterday';
  return DateFormat(
    date.year == now.year ? 'MMM d' : 'MMM d, yyyy',
  ).format(date);
}

/// The time in the user's time zone, with 12 or 24 hours as set on the device
String formatTime(BuildContext context, DateTime utcDate) =>
    TimeOfDay.fromDateTime(utcDate.toLocal()).format(context);
