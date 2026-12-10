import 'date_utils.dart';

/// Validation helpers enforced on both UI forms and state actions.
class StudyValidators {
  StudyValidators._();

  static String? validateStudyDate(String raw, {String? todayIso}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Date is required.';
    final parsed = StudyDateUtils.parseStrictDate(trimmed);
    if (parsed == null) {
      return 'Enter a valid calendar date (YYYY-MM-DD).';
    }
    final today = todayIso ?? StudyDateUtils.todayIso();
    if (StudyDateUtils.daysBetween(today, trimmed) > 0) {
      return 'Study date cannot be in the future.';
    }
    return null;
  }

  static String? validateExamDate(String raw, {String? todayIso}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Exam date is required.';
    if (StudyDateUtils.parseStrictDate(trimmed) == null) {
      return 'Enter a valid calendar date (YYYY-MM-DD).';
    }
    final today = todayIso ?? StudyDateUtils.todayIso();
    if (StudyDateUtils.daysBetween(today, trimmed) < 0) {
      return 'Exam date must be today or in the future.';
    }
    return null;
  }

  static String? validateSubject(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Subject is required.';
    if (trimmed.length < 2) return 'Subject must be at least 2 characters.';
    if (trimmed.length > 50) return 'Subject must be 50 characters or fewer.';
    return null;
  }

  static String? validateMinutes(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Minutes studied is required.';
    final value = int.tryParse(trimmed);
    if (value == null) return 'Enter a whole number of minutes.';
    if (value <= 0) return 'Minutes must be greater than 0.';
    if (value > 1440) return 'Single session cannot exceed 1,440 minutes (24h).';
    return null;
  }

  static String? validateConfidence(int? rating) {
    if (rating == null || rating < 1 || rating > 5) {
      return 'Confidence must be between 1 and 5.';
    }
    return null;
  }

  static String? validateWeeklyGoalHours(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Weekly goal is required.';
    final value = double.tryParse(trimmed);
    if (value == null || value.isNaN || value.isInfinite) {
      return 'Enter a valid number of hours.';
    }
    if (value <= 0) return 'Weekly goal must be greater than 0 hours.';
    if (value > 168) return 'Weekly goal cannot exceed 168 hours.';
    return null;
  }
}
