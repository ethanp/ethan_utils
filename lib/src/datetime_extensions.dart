import 'package:clock/clock.dart';
import 'package:intl/intl.dart';

/// Converts epoch milliseconds to [DateTime].
extension DateTimeFromMillis on int {
  DateTime get dateTimeFromMillis => DateTime.fromMillisecondsSinceEpoch(this);
}

/// Converts nullable epoch milliseconds to a nullable [DateTime].
extension NullableDateTimeFromMillis on int? {
  DateTime? get dateTimeFromMillis {
    if (this == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(this!);
  }
}

/// Minute offset from midnight as a 12-hour clock.
/// `0` and `24 * 60` are `12 AM`. On the hour, minutes are omitted (`6 PM`).
extension MinuteOfDayClock on int {
  String get clockFromMidnight =>
      DateTime(2000, 1, 1, 0, this).clockTime(omitZeroMinutes: true);
}

/// Extensions on DateTime.
extension DateTimeExtensions on DateTime {
  /// Check if same calendar day as another date.
  bool sameDayAs(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Check if this date is today.
  bool get isToday => sameDayAs(clock.now());

  /// Milliseconds since epoch as double.
  double get millisSinceEpoch => millisecondsSinceEpoch.toDouble();

  /// Start of day (local midnight).
  ///
  /// Subtracts the clock time from the epoch instant instead of calling
  /// `DateTime(year, month, day)`: the parts are already cached on this
  /// instance, and building a local [DateTime] from them costs ~37µs against
  /// ~12µs here, which matters in loops over thousands of rows. A DST change
  /// between this instant and midnight shifts the result by the clock change,
  /// so the hour is checked and corrected.
  DateTime get startOfDay {
    final int clockMillis =
        hour * Duration.millisecondsPerHour +
        minute * Duration.millisecondsPerMinute +
        second * Duration.millisecondsPerSecond +
        millisecond;
    final midnight = DateTime.fromMillisecondsSinceEpoch(
      millisecondsSinceEpoch - clockMillis,
      isUtc: isUtc,
    );
    if (midnight.hour == 0) return midnight;
    return DateTime.fromMillisecondsSinceEpoch(
      midnight.millisecondsSinceEpoch -
          (midnight.hour >= 12 ? midnight.hour - 24 : midnight.hour) *
              Duration.millisecondsPerHour,
      isUtc: isUtc,
    );
  }

  /// End of day (23:59:59.999).
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// First instant of this calendar month.
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// First instant of the next calendar month.
  DateTime get startOfNextMonth =>
      month == 12 ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);

  /// `YYYY-MM` for this date's year/month components.
  String get yearMonthKey {
    final month = this.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  /// Local calendar day as `YYYY-MM-DD`.
  String get dayKey {
    final local = toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  /// Midnight of the calendar day [days] away from this date.
  ///
  /// Shifts via the `DateTime` constructor rather than `Duration(days:)` so
  /// daylight-saving transitions never push the result off local midnight.
  /// The time component is always dropped, so the result is comparable with
  /// other midnight-keyed dates.
  DateTime shiftedByDays(int days) => DateTime(year, month, day + days);

  /// Absolute difference in local calendar days between this and [other].
  int calendarDayDiff(DateTime other) =>
      toLocal().startOfDay.difference(other.toLocal().startOfDay).inDays.abs();

  /// `Mar 5` in the current year, `Dec 16, '23` for other years.
  String get monthDayCaption {
    if (year != clock.now().year) {
      return DateFormat("MMM d, ''yy").format(this);
    }
    return DateFormat('MMM d').format(this);
  }

  /// Month and two-digit year, e.g. `Mar '26`.
  String get monthYearCaption => DateFormat("MMM ''yy").format(this);

  /// Local calendar date as `m/d/yy` (e.g. `8/23/26`).
  String get mdyy {
    final local = toLocal();
    final year = (local.year % 100).toString().padLeft(2, '0');
    return '${local.month}/${local.day}/$year';
  }

  /// Compact relative label (`just now`, `5m ago`, `3d ago`, `2w ago`,
  /// `4mo ago`, `1y ago`). When [includeClock] is true and the span is a
  /// week or longer, returns a calendar date with time instead.
  ///
  /// Wraps [relativeTimeShort] (shared unit ladder).
  String relativeTimeAgo({bool includeClock = false}) {
    final local = toLocal();
    final difference = clock.now().difference(local);
    if (includeClock && difference.inDays >= 7) {
      return DateFormat.MMMd().add_jm().format(local);
    }
    final short = relativeTimeShort();
    if (short == 'now') return 'just now';
    return '$short ago';
  }

  /// Local calendar date as `March 4, 2026`.
  String get fullDate {
    const months = [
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
    final local = toLocal();
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }

  /// `March 4` in the current year, [fullDate] (`March 4, 2025`) otherwise.
  String get fullDateOmittingCurrentYear {
    final local = toLocal();
    if (local.year != clock.now().year) return local.fullDate;
    return DateFormat('MMMM d').format(local);
  }

  /// `Saturday, November 28` in the current year,
  /// `Saturday, November 29, 2025` otherwise.
  String get weekdayDateOmittingCurrentYear {
    final local = toLocal();
    if (local.year != clock.now().year) {
      return DateFormat('EEEE, MMMM d, yyyy').format(local);
    }
    return DateFormat('EEEE, MMMM d').format(local);
  }

  /// `Today`, `Yesterday`, `Tomorrow`, `Last Friday` for 2 to 7 calendar days
  /// ago, `This Tuesday` for 2 to 7 days ahead, or
  /// [fullDateOmittingCurrentYear] (`March 4`, `March 4, 2025`). On a Monday,
  /// `Last Monday` is a week ago and `This Monday` a week ahead.
  String get relativeDayOrDate {
    final local = toLocal();
    final today = clock.now().startOfDay;
    final dateOnly = local.startOfDay;
    if (dateOnly.sameDayAs(today)) return 'Today';
    if (dateOnly.sameDayAs(today.shiftedByDays(-1))) return 'Yesterday';
    if (dateOnly.sameDayAs(today.shiftedByDays(1))) return 'Tomorrow';
    if (dateOnly.isBefore(today.shiftedByDays(-7)) ||
        dateOnly.isAfter(today.shiftedByDays(7))) {
      return local.fullDateOmittingCurrentYear;
    }
    final weekday = DateFormat('EEEE').format(local);
    return dateOnly.isBefore(today) ? 'Last $weekday' : 'This $weekday';
  }

  /// Local 12-hour clock: `2:30 PM`, or `2:30:05 PM` [withSeconds].
  /// [omitZeroMinutes] drops `:00` on the hour: `2 PM`. It does not apply
  /// [withSeconds].
  String clockTime({bool omitZeroMinutes = false, bool withSeconds = false}) {
    final local = toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final period = local.hour >= 12 ? 'PM' : 'AM';
    if (omitZeroMinutes && !withSeconds && local.minute == 0) {
      return '$hour $period';
    }
    final minute = local.minute.toString().padLeft(2, '0');
    if (!withSeconds) return '$hour:$minute $period';
    final second = local.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second $period';
  }

  /// `3/4/2026 at 2:30 PM`.
  String get dateAtTime {
    final local = toLocal();
    return '${local.month}/${local.day}/${local.year} at ${local.clockTime()}';
  }

  /// Unit-only relative label for tight UI (`now`, `5m`, `3h`, `2d`, `2w`,
  /// `2mo`, `1y`) — no “ago” suffix.
  String relativeTimeShort() {
    final difference = clock.now().difference(toLocal());
    if (difference.inMinutes < 1) return 'now';
    if (difference.inHours < 1) return '${difference.inMinutes}m';
    if (difference.inDays < 1) return '${difference.inHours}h';
    if (difference.inDays < 7) return '${difference.inDays}d';
    if (difference.inDays < 30) return '${difference.inDays ~/ 7}w';
    if (difference.inDays < 365) return '${difference.inDays ~/ 30}mo';
    return '${difference.inDays ~/ 365}y';
  }
}
