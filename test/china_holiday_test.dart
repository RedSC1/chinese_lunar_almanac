import 'package:chinese_lunar_almanac/chinese_lunar_almanac.dart';
import 'package:test/test.dart';

void main() {
  final cal = HuangliCalendar(timezone: 8.0);

  test('周末、假期、补班和休息日各自独立，按展示日期查询', () {
    for (final (day, weekend, holiday, makeup, work, name) in [
      (1, false, true, false, false, '元旦'),
      (3, true, true, false, false, '元旦'),
      (4, true, false, true, true, '元旦'),
      (5, false, false, false, true, null),
      (10, true, false, false, false, null),
    ]) {
      final d = cal.getDay(2026, 1, day, hour: 23);
      expect(d.isWeekend, weekend);
      expect(d.isHoliday, holiday);
      expect(d.isMakeupWorkday, makeup);
      expect(d.isWorkday, work);
      expect(d.isRestDay, !work);
      expect(d.holidayName, name);
    }
    expect(cal.getDay(2026, 1, 4).festivals, isNot(contains('元旦')));
  });

  test('按实际日期处理跨年、合并假期和闰日', () {
    expect(ChinaHoliday.lookup(2006, 12, 30)!.isMakeupWorkday, isTrue);
    expect(ChinaHoliday.lookup(2022, 12, 31)!.holidayName, '元旦');
    expect(ChinaHoliday.lookup(2023, 10, 1)!.holidayName, '中秋节、国庆节');
    expect(ChinaHoliday.lookup(2024, 2, 29)!.isWorkday, isTrue);
    expect(ChinaHoliday.lookup(2027, 10, 9)!.isMakeupWorkday, isTrue);
    expect(() => ChinaHoliday.lookup(2023, 2, 29), throwsArgumentError);
  });

  test('明确上班的周一不算周末补班，连休但未列出的周末仍是普通周末', () {
    final monday = ChinaHoliday.lookup(2020, 2, 3)!;
    expect(monday.isWorkday, isTrue);
    expect(monday.isMakeupWorkday, isFalse);
    final sunday = ChinaHoliday.lookup(2023, 12, 31)!;
    expect(sunday.isRestDay, isTrue);
    expect(sunday.isHoliday, isFalse);
    expect(sunday.holidayName, isNull);
  });

  test('超出范围仍能判断星期，不推测放假安排', () {
    expect(ChinaHoliday.lookup(2006, 12, 29), isNull);
    expect(ChinaHoliday.lookup(2027, 12, 31), isNotNull);
    final d = cal.getDay(2028, 1, 1);
    expect(d.isWeekend, isTrue);
    expect(d.isHoliday, isNull);
    expect(d.isWorkday, isNull);
    expect(d.isRestDay, isNull);
    expect(d.isMakeupWorkday, isNull);
    expect(d.holidayName, isNull);
  });

  test('逐日核对 2006-12-30 至 2027-12-31 的状态和记录数', () {
    var holidays = 0, makeup = 0, named = 0;
    for (
      var date = DateTime.utc(2006, 12, 30);
      date.year <= 2027;
      date = date.add(const Duration(days: 1))
    ) {
      final d = ChinaHoliday.lookup(date.year, date.month, date.day)!;
      expect(d.isWeekend, date.weekday >= 6);
      expect(d.isRestDay, d.isHoliday || (d.isWeekend && !d.isMakeupWorkday));
      if (d.isHoliday) holidays++;
      if (d.isMakeupWorkday) makeup++;
      if (d.holidayName != null) named++;
    }
    expect((holidays, makeup, named), (574, 137, 712));
  });
}
