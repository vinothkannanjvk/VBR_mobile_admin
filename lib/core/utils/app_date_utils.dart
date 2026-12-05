/// Pure date-string parsing and month-stepping helpers (no device-clock overrides).
class AppDateUtils {
  AppDateUtils._();

  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _fullMonths = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// Formats a [DateTime] as 'MMMM yyyy' (e.g. 'December 2026').
  static String formatMonthYear(DateTime date) {
    return '${_fullMonths[date.month - 1]} ${date.year}';
  }

  /// Parses a 'MMMM yyyy' string (e.g. 'December 2026') or returns null.
  static DateTime? parseMonthYear(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length != 2) return null;
    final monthIndex = _fullMonths.indexWhere(
      (m) => m.toLowerCase() == parts[0].toLowerCase(),
    );
    final year = int.tryParse(parts[1]);
    if (monthIndex < 0 || year == null) return null;
    return DateTime(year, monthIndex + 1, 1);
  }

  /// Extracts a 'MMMM yyyy' label from an admin date string such as
  /// '03 Dec 2026' or '03 / 12 / 2026' / '03 / 12 / 26'.
  static String extractMonthYear(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return '';

    final fullMatch = parseMonthYear(trimmed);
    if (fullMatch != null) return formatMonthYear(fullMatch);

    // Match 'dd MMM yyyy' e.g. '03 Dec 2026'
    final textParts = trimmed.split(RegExp(r'\s+'));
    if (textParts.length >= 3) {
      final monthStr = textParts[1].toLowerCase();
      final shortIdx = _shortMonths.indexWhere((m) => m.toLowerCase() == monthStr);
      final fullIdx = _fullMonths.indexWhere((m) => m.toLowerCase() == monthStr);
      final monthIdx = shortIdx >= 0 ? shortIdx : fullIdx;
      final year = int.tryParse(textParts[2]);
      if (monthIdx >= 0 && year != null) {
        return '${_fullMonths[monthIdx]} $year';
      }
    }

    // Match numeric 'dd / MM / yyyy' or 'dd/MM/yy' or 'dd-MM-yyyy'
    final numMatch = RegExp(r'^(\d{1,2})\s*[/\-]\s*(\d{1,2})\s*[/\-]\s*(\d{2,4})$')
        .firstMatch(trimmed);
    if (numMatch != null) {
      final month = int.tryParse(numMatch.group(2)!);
      var year = int.tryParse(numMatch.group(3)!);
      if (month != null && month >= 1 && month <= 12 && year != null) {
        if (year < 100) year += 2000;
        return '${_fullMonths[month - 1]} $year';
      }
    }

    return '';
  }

  /// Safely adds [deltaMonths] to [base], normalized to the first day of the month.
  static DateTime addMonths(DateTime base, int deltaMonths) {
    return DateTime(base.year, base.month + deltaMonths, 1);
  }

  /// Formats [date] (defaults to `DateTime.now()`) as 'dd / MM / yy' (e.g. '05 / 12 / 26').
  static String todaySlashDate([DateTime? date]) {
    final d = date ?? DateTime.now();
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = (d.year % 100).toString().padLeft(2, '0');
    return '$dd / $mm / $yy';
  }

  /// Formats [date] (defaults to `DateTime.now()`) as 'dd MMM yyyy' (e.g. '05 Dec 2026').
  static String todayDisplayDate([DateTime? date]) {
    final d = date ?? DateTime.now();
    final dd = d.day.toString().padLeft(2, '0');
    final mmm = _shortMonths[d.month - 1];
    return '$dd $mmm ${d.year}';
  }

  /// Formats [date] (defaults to `DateTime.now()`) as 'dd MMM yyyy, hh:mm AM/PM'.
  static String todayTimestampDisplay([DateTime? date]) {
    final d = date ?? DateTime.now();
    final base = todayDisplayDate(d);
    final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final hh = hour12.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    final ampm = d.hour >= 12 ? 'PM' : 'AM';
    return '$base, $hh:$min $ampm';
  }

  /// Returns current month & year as 'MMMM yyyy' (e.g. 'December 2026').
  static String currentMonthYear([DateTime? date]) {
    return formatMonthYear(date ?? DateTime.now());
  }
}
