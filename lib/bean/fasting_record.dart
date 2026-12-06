import '../local/json_safe.dart';

/// 断食记录 —— `bean/fasting_record.dart`。
///
/// 字段名取自 `libapp.so` 的 JSON key 取证，见 `docs/04-data-models.md`。
class FastingRecord {
  const FastingRecord({
    this.recordId = 0,
    this.recordDate = '',
    this.fastingHourTotal = 0,
    this.fastingDayTotal = 0,
    this.fastingPerDayHour = 0,
    this.fastingPerDayMinute = 0,
    this.fastingStatus = 0,
  });

  final int recordId;
  final String recordDate;
  final double fastingHourTotal;
  final int fastingDayTotal;
  final int fastingPerDayHour;
  final int fastingPerDayMinute;
  final int fastingStatus;

  static const FastingRecord empty = FastingRecord();

  factory FastingRecord.fromJson(Map<String, dynamic> j) => FastingRecord(
        recordId: j.intOf('recordId'),
        recordDate: j.strOf('recordDate'),
        fastingHourTotal: j.doubleOf('fastingHourTotal'),
        fastingDayTotal: j.intOf('fastingDayTotal'),
        fastingPerDayHour: j.intOf('fastingPerDayHour'),
        fastingPerDayMinute: j.intOf('fastingPerDayMinute'),
        fastingStatus: j.intOf('fastingStatus'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'recordId': recordId,
        'recordDate': recordDate,
        'fastingHourTotal': fastingHourTotal,
        'fastingDayTotal': fastingDayTotal,
        'fastingPerDayHour': fastingPerDayHour,
        'fastingPerDayMinute': fastingPerDayMinute,
        'fastingStatus': fastingStatus,
      };
}
