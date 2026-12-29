import 'dart:convert';
import 'dart:typed_data';

import '../data/holiday_cn.dart';

/// 中国大陆统一放假安排。按公历年月日查询，不转换时区。
class ChinaHoliday {
  static final _start = DateTime.utc(
    holidayStart.$1,
    holidayStart.$2,
    holidayStart.$3,
  );
  static final _states = base64Decode(holidayStates);

  // 仅在首次读取假期名称时展开稀疏索引。
  static final _names = _decodeNames();

  static int _state(int index) =>
      (_states[index >> 2] >> ((index & 3) * 2)) & 3;

  static Uint8List _decodeNames() {
    final ids = base64Decode(holidayNameIds);
    final result = Uint8List(holidayDayCount);
    var n = 0;
    for (var i = 0; i < holidayDayCount; i++) {
      if (_state(i) == 0) continue;
      result[i] = (ids[n >> 1] >> ((n & 1) * 4)) & 15;
      n++;
    }
    return result;
  }

  /// 超出数据范围返回 null。无效公历日期抛出 ArgumentError。
  static ChinaHoliday? lookup(int year, int month, int day) {
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw ArgumentError('无效公历日期 $year-$month-$day');
    }
    final index = date.difference(_start).inDays;
    if (index < 0 || index >= holidayDayCount) return null;
    return ChinaHoliday._(index, date.weekday >= DateTime.saturday);
  }

  const ChinaHoliday._(this._index, this.isWeekend);
  final int _index;

  /// 自然星期六或星期日，与放假、补班独立。
  final bool isWeekend;

  /// 放假安排中明确列为休息的日期，含其中的周末。
  bool get isHoliday => _state(_index) == 1;

  /// 周末被明确安排上班。
  bool get isMakeupWorkday => isWeekend && _state(_index) == 2;

  /// 标准双休制下的工作日，含补班。
  bool get isWorkday => _state(_index) == 2 || (!isWeekend && !isHoliday);

  /// 实际休息日，含普通周末。
  bool get isRestDay => !isWorkday;

  /// 放假及相关上班安排对应的原始名称，普通日期为 null。
  String? get holidayName =>
      _state(_index) == 0 ? null : holidayNames[_names[_index]];
}
