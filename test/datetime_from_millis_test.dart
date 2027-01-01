import 'package:clock/clock.dart';
import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dateTimeFromMillis', () {
    test('converts int milliseconds', () {
      expect(0.dateTimeFromMillis, DateTime.fromMillisecondsSinceEpoch(0));
      expect(
        1700000000000.dateTimeFromMillis,
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
    });

    test('returns null for null int', () {
      const int? millis = null;
      expect(millis.dateTimeFromMillis, isNull);
    });

    test('converts non-null nullable int', () {
      const int millis = 1000;
      expect(
        millis.dateTimeFromMillis,
        DateTime.fromMillisecondsSinceEpoch(1000),
      );
    });
  });

  group('calendarDayDiff', () {
    test('same local calendar day is zero', () {
      final morning = DateTime(2026, 5, 1, 9);
      final evening = DateTime(2026, 5, 1, 23, 59);
      expect(morning.calendarDayDiff(evening), 0);
    });

    test('counts whole local calendar days apart', () {
      final friday = DateTime(2026, 5, 1, 16);
      final monday = DateTime(2026, 5, 4, 10);
      expect(friday.calendarDayDiff(monday), 3);
      expect(monday.calendarDayDiff(friday), 3);
    });
  });

  group('month and day keys', () {
    test('yearMonthKey and startOfMonth', () {
      final date = DateTime(2026, 5, 17, 15);
      expect(date.yearMonthKey, '2026-05');
      expect(date.startOfMonth, DateTime(2026, 5, 1));
      expect(date.startOfNextMonth, DateTime(2026, 6, 1));
    });

    test('dayKey uses local calendar day', () {
      final date = DateTime(2026, 5, 4, 10, 30);
      expect(date.dayKey, '2026-05-04');
    });
  });

  group('asCents', () {
    test('parses decimal amounts', () {
      expect('-12.34'.asCents, -1234);
      expect('0.1'.asCents, 10);
      expect('100'.asCents, 10000);
    });
  });

  group('formatCents', () {
    test('formats with two decimal places', () {
      expect(formatCents(1234), r'$12.34');
    });
  });

  group('niceNumber', () {
    test('snaps to 1/2/5 × 10^n', () {
      expect(1200.niceNumber(round: true), 1000);
      expect(3000.niceNumber(round: true), 5000);
    });
  });

  group('asCompactCount', () {
    test('keeps small values plain', () {
      expect(324.asCompactCount, '324');
      expect(0.asCompactCount, '0');
    });

    test('uses k and M suffixes', () {
      expect(1000.asCompactCount, '1k');
      expect(1200.asCompactCount, '1.2k');
      expect(10845.asCompactCount, '10.8k');
      expect(1500000.asCompactCount, '1.5M');
    });
  });

  group('stableHash', () {
    test('stableHash is deterministic', () {
      expect('abc'.stableHash, 'abc'.stableHash);
      expect('abc'.stableHash, isNot('abd'.stableHash));
    });
  });

  group('mdyy', () {
    test('formats local calendar date as m/d/yy', () {
      expect(DateTime(2026, 8, 23).mdyy, '8/23/26');
      expect(DateTime(2009, 1, 5).mdyy, '1/5/09');
    });
  });

  group('relativeTimeAgo', () {
    test('uses compact units through years', () {
      final now = clock.now();
      expect(now.relativeTimeAgo(), 'just now');
      expect(
        now.subtract(const Duration(minutes: 5)).relativeTimeAgo(),
        '5m ago',
      );
      expect(
        now.subtract(const Duration(hours: 3)).relativeTimeAgo(),
        '3h ago',
      );
      expect(now.subtract(const Duration(days: 2)).relativeTimeAgo(), '2d ago');
      expect(
        now.subtract(const Duration(days: 14)).relativeTimeAgo(),
        '2w ago',
      );
      expect(
        now.subtract(const Duration(days: 60)).relativeTimeAgo(),
        '2mo ago',
      );
      expect(
        now.subtract(const Duration(days: 400)).relativeTimeAgo(),
        '1y ago',
      );
    });

    test('includeClock keeps a dated clock after a week', () {
      final stamped = clock.now().subtract(const Duration(days: 10));
      expect(
        stamped.relativeTimeAgo(includeClock: true),
        isNot(contains('ago')),
      );
    });
  });

  group('relativeTimeShort', () {
    test('omits ago suffix', () {
      final now = clock.now();
      expect(now.relativeTimeShort(), 'now');
      expect(
        now.subtract(const Duration(minutes: 5)).relativeTimeShort(),
        '5m',
      );
      expect(now.subtract(const Duration(hours: 3)).relativeTimeShort(), '3h');
      expect(now.subtract(const Duration(days: 2)).relativeTimeShort(), '2d');
    });
  });

  group('monthDayCaption', () {
    test('omits year for dates in the current year', () {
      final currentYear = clock.now().year;
      expect(DateTime(currentYear, 3, 5).monthDayCaption, 'Mar 5');
    });

    test('adds abbreviated year for prior-year dates', () {
      expect(DateTime(2023, 12, 16).monthDayCaption, "Dec 16, '23");
    });

    test('adds abbreviated year for future-year dates', () {
      expect(
        DateTime(clock.now().year + 1, 3, 5).monthDayCaption,
        "Mar 5, '${((clock.now().year + 1) % 100).toString().padLeft(2, '0')}",
      );
    });
  });

  group('fullDate', () {
    test('uses the English month name', () {
      expect(DateTime(2026, 3, 4).fullDate, 'March 4, 2026');
    });
  });

  group('fullDateOmittingCurrentYear', () {
    test('drops the year in the current year only', () {
      final int currentYear = clock.now().year;
      expect(
        DateTime(currentYear, 3, 4).fullDateOmittingCurrentYear,
        'March 4',
      );
      expect(DateTime(2020, 3, 4).fullDateOmittingCurrentYear, 'March 4, 2020');
    });
  });

  group('weekdayDateOmittingCurrentYear', () {
    test('drops the year in the current year only', () {
      final int currentYear = clock.now().year;
      expect(
        DateTime(currentYear, 3, 4).weekdayDateOmittingCurrentYear,
        endsWith(', March 4'),
      );
      expect(
        DateTime(2020, 3, 4).weekdayDateOmittingCurrentYear,
        'Wednesday, March 4, 2020',
      );
    });
  });

  group('relativeDayOrDate', () {
    test('names yesterday, today and tomorrow, otherwise the full date', () {
      final now = clock.now();
      expect(now.relativeDayOrDate, 'Today');
      expect(now.shiftedByDays(-1).relativeDayOrDate, 'Yesterday');
      expect(now.shiftedByDays(1).relativeDayOrDate, 'Tomorrow');
      expect(
        now.shiftedByDays(1).endOfDay.toUtc().relativeDayOrDate,
        'Tomorrow',
      );
      expect(DateTime(2020, 3, 4).relativeDayOrDate, 'March 4, 2020');
    });

    test('names the weekday for 2 to 7 days ago and ahead', () {
      const weekdays = [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      final now = clock.now();
      for (var daysAway = 2; daysAway <= 7; daysAway++) {
        for (final (day, which) in [
          (now.shiftedByDays(-daysAway), 'Last'),
          (now.shiftedByDays(daysAway), 'This'),
        ]) {
          final words = '$which ${weekdays[day.weekday - 1]}';
          expect(day.relativeDayOrDate, words);
          expect(day.endOfDay.toUtc().relativeDayOrDate, words);
        }
      }
    });

    test('dates 8 days ago and 8 days ahead', () {
      final now = clock.now();
      for (final daysAhead in [-8, 8]) {
        final day = now.shiftedByDays(daysAhead);
        expect(day.relativeDayOrDate, day.fullDateOmittingCurrentYear);
      }
    });
  });

  group('clockTime and dateAtTime', () {
    test('to the second, on the hour too', () {
      expect(
        DateTime(
          2026,
          3,
          4,
          14,
          0,
          5,
        ).clockTime(omitZeroMinutes: true, withSeconds: true),
        '2:00:05 PM',
      );
    });

    test('formats a 12-hour clock', () {
      expect(DateTime(2026, 3, 4, 14, 30).clockTime(), '2:30 PM');
      expect(DateTime(2026, 3, 4, 0, 5).clockTime(), '12:05 AM');
      expect(DateTime(2026, 3, 4, 12, 0).clockTime(), '12:00 PM');
      expect(DateTime(2026, 3, 4, 0, 0).clockTime(), '12:00 AM');
      expect(
        DateTime(2026, 3, 4, 15, 0).clockTime(omitZeroMinutes: true),
        '3 PM',
      );
      expect(DateTime(2026, 3, 4, 14, 30).dateAtTime, '3/4/2026 at 2:30 PM');
    });

    test('minute of day is a clock from midnight', () {
      expect(0.clockFromMidnight, '12 AM');
      expect((12 * 60).clockFromMidnight, '12 PM');
      expect((19 * 60 + 41).clockFromMidnight, '7:41 PM');
      expect((24 * 60).clockFromMidnight, '12 AM');
    });
  });

  group('startOfDay', () {
    test('drops the clock time on an ordinary day', () {
      expect(
        DateTime(2026, 4, 5, 10, 11, 12, 130, 400).startOfDay,
        DateTime(2026, 4, 5),
      );
      expect(DateTime(2026, 4, 5).startOfDay, DateTime(2026, 4, 5));
    });

    test('stays on the calendar day across a DST change', () {
      // Spring forward and fall back in US time zones; a plain subtraction
      // of the clock time would land an hour off on these days.
      expect(DateTime(2026, 3, 8, 15).startOfDay, DateTime(2026, 3, 8));
      expect(DateTime(2026, 3, 8, 1, 30).startOfDay, DateTime(2026, 3, 8));
      expect(DateTime(2026, 11, 1, 15).startOfDay, DateTime(2026, 11, 1));
      expect(DateTime(2026, 11, 1, 0, 30).startOfDay, DateTime(2026, 11, 1));
    });

    test('keeps UTC instants in UTC', () {
      expect(
        DateTime.utc(2026, 4, 5, 23, 59).startOfDay,
        DateTime.utc(2026, 4, 5),
      );
    });
  });
}
