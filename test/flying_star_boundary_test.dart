import 'package:chinese_lunar_almanac/chinese_lunar_almanac.dart';
import 'package:test/test.dart';

void main() {
  void check(NineStarBoard board, AstroDateTime time, int year, int month) {
    expect(
      board.getYearBoard(time).centerStar.number,
      year,
      reason: '年盘 $time',
    );
    expect(
      board.getMonthBoard(time).centerStar.number,
      month,
      reason: '月盘 $time',
    );
  }

  for (final historical in [false, true]) {
    test('冬至和元旦不换年，小寒只换月，立春同时换年月（历史=$historical）', () {
      final board = NineStarBoard(useHistoricalSolarTerms: historical);
      // 乙巳年二黑入中，寅月起二黑，子月一白、丑月九紫。
      for (final t in [
        AstroDateTime(2025, 12, 20),
        AstroDateTime(2025, 12, 23),
        AstroDateTime(2025, 12, 31, 23),
        AstroDateTime(2026, 1, 1),
        AstroDateTime(2026, 1, 4),
      ]) {
        check(board, t, 2, 1);
      }
      check(board, AstroDateTime(2026, 1, 5), 2, 9);
      check(board, AstroDateTime(2026, 2, 3, 22, 59, 59), 2, 9);
      check(board, AstroDateTime(2026, 2, 3, 23), 1, 8);
      check(board, AstroDateTime(2026, 3, 5), 1, 7);
    });
  }

  test('分早晚子时的整日模式在午夜换盘', () {
    for (final mode in [RatHourMode.todayGan, RatHourMode.tomorrowGan]) {
      final board = NineStarBoard(ratHourMode: mode);
      check(board, AstroDateTime(2026, 2, 3, 23, 59, 59), 2, 9);
      check(board, AstroDateTime(2026, 2, 4), 1, 8);
    }
  });

  test('精确交节以实际瞬间为界，不能提前一秒换盘', () {
    final board = NineStarBoard(exactJieQiTime: true);
    check(board, AstroDateTime(2025, 12, 31, 23, 30), 2, 1);
    final spring = AstroDateTime.fromBJJ2000(getSpecificJieQi(2026, 21));
    check(board, AstroDateTime(2026, 2, 4, 4, 2, 8), 2, 9);
    check(board, spring, 1, 8);
    final insects = AstroDateTime.fromBJJ2000(getSpecificJieQi(2026, 23));
    check(board, insects.subtract(const Duration(milliseconds: 500)), 1, 8);
    check(board, insects, 1, 7);
  });

  test('立春在 23 点后时，年盘与月盘使用同一子时日界', () {
    // 2017 年立春在 2 月 3 日 23:34，子初换日时属于下一命理日。
    final board = NineStarBoard();
    check(board, AstroDateTime(2017, 2, 3, 22), 2, 9);
    check(board, AstroDateTime(2017, 2, 3, 23), 1, 8);
  });

  test('农历模式仍以春节为年界', () {
    final board = NineStarBoard(boundary: Boundary.lunar);
    check(board, AstroDateTime(2026, 2, 4, 12), 2, 9);
    check(board, AstroDateTime(2026, 2, 17, 12), 1, 8);
  });
}
