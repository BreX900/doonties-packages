import 'dart:async';

import 'package:meker/src/cron/cron_job.dart';
import 'package:timezone/data/latest_10y.dart' as tz_db;
import 'package:timezone/timezone.dart' as tz;

final class Cron {
  final _jobs = <CronJob>[];

  List<CronJob> get jobs => List.unmodifiableOf(_jobs);

  Cron();

  void add(CronJob job) {
    _jobs.add(job);
  }

  void addAll(Iterable<CronJob> jobs) {
    _jobs.addAll(jobs);
  }

  void start() {
    tz_db.initializeTimeZones();

    for (final job in _jobs) {
      unawaited(_startJob(job));
    }
  }

  Future<void> _startJob(CronJob job) async {
    final now = tz.TZDateTime.now(tz.getLocation(job.timezone));

    var nextAt = _findNext(job, now, now.copyWith(second: 0, millisecond: 0, microsecond: 0));
    if (nextAt.isBefore(now)) nextAt = nextAt.copyWith(day: nextAt.day + 1);

    await job.wait(nextAt, nextAt.difference(now));

    await job.executeGuarded();

    unawaited(_startJob(job));
  }

  DateTime _findNext(CronJob job, DateTime now, DateTime nextAt) {
    const nextIn = Duration(minutes: 1);
    var nextAt = now.add(nextIn);

    final hours = job.weekdays != null || job.days != null ? job.hours ?? [0] : job.hours;
    final minutes = hours != null ? job.minutes ?? [0] : job.minutes;

    while (true) {
      if ((job.weekdays?.contains(nextAt.weekday) ?? true) &&
          (job.days?.contains(nextAt.day) ?? true) &&
          (hours?.contains(nextAt.hour) ?? true) &&
          (minutes?.contains(nextAt.minute) ?? true)) {
        return nextAt;
      }

      nextAt = nextAt.add(nextIn);
    }
  }
}

extension TZDateTimeExtensions on tz.TZDateTime {
  tz.TZDateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
    bool? isUtc,
  }) {
    return tz.TZDateTime(
      location,
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
      hour ?? this.hour,
      minute ?? this.minute,
      second ?? this.second,
      millisecond ?? this.millisecond,
      microsecond ?? this.microsecond,
    );
  }
}
