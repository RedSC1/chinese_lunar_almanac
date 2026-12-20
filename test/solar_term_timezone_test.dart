import 'package:chinese_lunar_almanac/chinese_lunar_almanac.dart';
import 'package:test/test.dart';

void main() {
  for (final exact in [false, true]) {
    test('北京时间凌晨交节按本地日期归日，精确节令=$exact', () {
      final cal = HuangliCalendar(timezone: 8, exactJieQiTime: exact);
      final eve = cal.getDay(2026, 2, 3);
      final spring = cal.getDay(2026, 2, 4);
      expect(eve.solarTerm, isNull);
      expect(eve.inauspiciousGods, contains('四绝'));
      expect(spring.solarTerm, '立春');
      expect(spring.solarTermTime!.day, 4);
      expect(spring.solarTermTime!.timeZone, 8);
      expect(spring.yearGanZhi.index, isNot(eve.yearGanZhi.index));
      expect(
        cal.getDay(2026, 2, 4, hour: 1).yearGanZhi.index,
        exact ? eve.yearGanZhi.index : spring.yearGanZhi.index,
      );
      expect(cal.getDay(2026, 12, 21).inauspiciousGods, contains('四离'));
      expect(cal.getDay(2026, 12, 22).solarTerm, '冬至');
    });
  }

  test('半小时时区按当地午夜判定节气和四绝', () {
    const cal = HuangliCalendar(timezone: 3.5);
    final spring = cal.getDay(2026, 2, 3);
    expect(spring.solarTerm, '立春');
    final t = spring.solarTermTime!;
    expect([t.day, t.hour, t.minute, t.timeZone], [3, 23, 32, 3.5]);
    expect(cal.getDay(2026, 2, 2).inauspiciousGods, contains('四绝'));
    expect(cal.getDay(2026, 2, 4).solarTerm, isNull);
  });
}
