import 'package:chinese_lunar_almanac/chinese_lunar_almanac.dart';
import 'package:chinese_lunar_almanac/src/calculators/god_calc.dart';
import 'package:chinese_lunar_almanac/src/data/god_grid_type_a.dart';
import 'package:chinese_lunar_almanac/src/data/god_rules_type_a.dart';
import 'package:test/test.dart';

void main() {
  test('A 类预计算网格的 144 格与规则表逐项一致', () {
    for (var month = 0; month < 12; month++) {
      for (var branch = 0; branch < 12; branch++) {
        final expected = TypeAGodRules.all.entries
            .where((rule) => rule.value[month] == branch)
            .map((rule) => rule.key.index);
        expect(
          TypeAGrid.lookup(month, branch),
          unorderedEquals(expected),
          reason: 'month=$month branch=$branch',
        );
      }
    }
  });

  test('cnlunar 0.2.5 起例覆盖十二月建和六十日柱', () {
    const stems = '甲乙丙丁戊己庚辛壬癸';
    const branches = '子丑寅卯辰巳午未申酉戌亥';
    final wishes = '癸丑 甲子 乙亥 甲戌 乙酉 丙申 丁未 戊午 己巳 庚辰 辛卯 壬寅'.split(' ');
    for (var month = 0; month < 12; month++) {
      for (var day = 0; day < 60; day++) {
        final gods = GodCalculator.calculateAll(
          monthIndex: month,
          dayGanZhiIndex: day,
          yearGanZhiIndex: 0,
          lunarMonth: (month + 10) % 12 + 1,
          lunarDay: 1,
          seasonIndex: ((month + 10) % 12) ~/ 3,
          monthSeasonTypeIndex: month % 3,
          day28Star: '角',
          date: AstroDateTime(2026, 1, 1),
        );
        final pillar = stems[day % 10] + branches[day % 12];
        final reason = '${branches[month]}月 $pillar日';
        final officer = (day - month) % 12;
        expect(gods.has(AlmanacGod.da_hao.index), officer == 6, reason: reason);
        expect(
          gods.has(AlmanacGod.xiao_hao.index),
          officer == 5,
          reason: reason,
        );
        expect(
          gods.has(AlmanacGod.jiu_kong.index),
          branches[day % 12] == '戌未辰丑'[month % 4],
          reason: reason,
        );
        expect(
          gods.has(AlmanacGod.tian_yuan.index),
          pillar == wishes[month],
          reason: reason,
        );
      }
    }
  });

  test('丑月癸未日触发大耗、九空，不再触发天愿，宜忌同步更新', () {
    final day = HuangliCalendar(
      timezone: 8.0,
      exactJieQiTime: false,
    ).getDay(2026, 1, 9, hour: 12);
    expect(day.inauspiciousGods, containsAll(['大耗', '九空']));
    expect(day.auspiciousGods, isNot(contains('天愿')));
    expect(day.tabooActivities, containsAll(['开市', '纳财']));
  });
}
