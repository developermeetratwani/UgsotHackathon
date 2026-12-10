/// Pure calendar date helpers immune to DST and UTC offset shifts.
class StudyDateUtils {
  StudyDateUtils._();

  static final RegExp _isoRegex = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String todayIso([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return formatLocalDate(dt);
  }

  static String formatLocalDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses YYYY-MM-DD strictly, returning null for impossible dates like 2026-02-30.
  static DateTime? parseStrictDate(String raw) {
    final trimmed = raw.trim();
    final match = _isoRegex.firstMatch(trimmed);
    if (match == null) return null;

    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    if (year < 2000 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }

    final candidate = DateTime(year, month, day);
    if (candidate.year != year || candidate.month != month || candidate.day != day) {
      return null;
    }
    return candidate;
  }

  /// Exact integer calendar day delta: (toIso - fromIso).
  static int daysBetween(String fromIso, String toIso) {
    final a = parseStrictDate(fromIso);
    final b = parseStrictDate(toIso);
    if (a == null || b == null) return 0;
    final utcA = DateTime.utc(a.year, a.month, a.day);
    final utcB = DateTime.utc(b.year, b.month, b.day);
    return utcB.difference(utcA).inDays;
  }

  static String addDays(String iso, int deltaDays) {
    final parsed = parseStrictDate(iso) ?? DateTime.now();
    final utc = DateTime.utc(parsed.year, parsed.month, parsed.day).add(
      Duration(days: deltaDays),
    );
    return formatLocalDate(DateTime(utc.year, utc.month, utc.day));
  }

  /// "This week" = last 7 days including today and the 6 days before it.
  static bool isWithinLast7Days(String entryDate, String todayIso) {
    final diff = daysBetween(entryDate, todayIso);
    return diff >= 0 && diff <= 6;
  }

  static String formatFriendly(String iso, String todayIso) {
    final diff = daysBetween(iso, todayIso);
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    final parsed = parseStrictDate(iso);
    if (parsed == null) return iso;
    return '${parsed.day} ${_months[parsed.month - 1]} ${parsed.year}';
  }

  static String formatHours(double hours) {
    final rounded = (hours * 10).round() / 10;
    if (rounded == rounded.roundToDouble()) {
      return '${rounded.toInt()}';
    }
    return rounded.toStringAsFixed(1);
  }

  static String formatMinutesCompact(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }
}
