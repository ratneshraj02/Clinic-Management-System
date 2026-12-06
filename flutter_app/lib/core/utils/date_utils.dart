// Date / time formatting helpers.
import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  /// Format an ISO-8601 datetime string to "Mon, 5 Dec 2026 • 10:00 AM".
  static String formatDateTime(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    try {
      final dt = DateTime.parse(iso);
      return DateFormat('EEE, d MMM yyyy • hh:mm a').format(dt);
    } catch (_) {
      return iso;
    }
  }

  /// Format an ISO-8601 datetime string to "5 Dec 2026".
  static String formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    try {
      return DateFormat('d MMM yyyy').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  /// Format an ISO-8601 datetime string to "10:00 AM".
  static String formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    try {
      return DateFormat('hh:mm a').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  /// "YYYY-MM-DD" for API query parameters.
  static String inputDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// Full ISO-8601 timestamp for a local date, e.g. 2026-12-05T00:00:00.000Z.
  static String startOfDayIso(DateTime d) =>
      DateTime(d.year, d.month, d.day).toUtc().toIso8601String();

  static String endOfDayIso(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999)
          .toUtc()
          .toIso8601String();
}

/// Format money with two decimals and optional currency prefix.
String money(num? amount, {String prefix = '₹'}) {
  if (amount == null) return '-';
  return '$prefix${amount.toStringAsFixed(2)}';
}
