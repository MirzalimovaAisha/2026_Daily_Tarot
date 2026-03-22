import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// ─── 생년월일 선택 다이얼로그 ───
class BirthDatePickerDialog extends StatefulWidget {
  final DateTime? initialDate;

  const BirthDatePickerDialog({super.key, this.initialDate});

  @override
  State<BirthDatePickerDialog> createState() => _BirthDatePickerDialogState();
}

class _BirthDatePickerDialogState extends State<BirthDatePickerDialog> {
  late FixedExtentScrollController _yearCtrl;
  late FixedExtentScrollController _monthCtrl;
  late FixedExtentScrollController _dayCtrl;

  final int _startYear = 1950;
  final DateTime _now = DateTime.now();

  late int _selectedYear;
  late int _selectedMonth;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final init = widget.initialDate ?? DateTime(2000, 1, 1);
    _selectedYear = init.year;
    _selectedMonth = init.month;
    _selectedDay = init.day;

    _yearCtrl = FixedExtentScrollController(initialItem: _selectedYear - _startYear);
    _monthCtrl = FixedExtentScrollController(initialItem: _selectedMonth - 1);
    _dayCtrl = FixedExtentScrollController(initialItem: _selectedDay - 1);
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    _monthCtrl.dispose();
    _dayCtrl.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  bool _isValidDate() {
    final picked = DateTime(_selectedYear, _selectedMonth, _selectedDay);
    return picked.isBefore(_now) ||
        picked.isAtSameMomentAs(DateTime(_now.year, _now.month, _now.day));
  }

  @override
  Widget build(BuildContext context) {
    final maxDay = _daysInMonth(_selectedYear, _selectedMonth);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 40),
      child: Container(
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xff340B57), Color(0xff1D0630)]
            ),
          borderRadius: BorderRadius.circular(30)
        ),
        padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 타이틀 (왼쪽 정렬) ──
            Text(
              "생년월일 선택",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: "NotoSansKR",
              ),
            ),
            SizedBox(height: 12),
            Divider(color: Colors.white12, height: 1),

            // ── 스크롤 피커 ──
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  // 년
                  Expanded(
                    flex: 3,
                    child: _buildWheel(
                      controller: _yearCtrl,
                      count: _now.year - _startYear + 1,
                      labelOf: (i) => "${_startYear + i}",
                      onChanged: (i) {
                        setState(() {
                          _selectedYear = _startYear + i;
                          final max = _daysInMonth(_selectedYear, _selectedMonth);
                          if (_selectedDay > max) {
                            _selectedDay = max;
                            _dayCtrl.jumpToItem(_selectedDay - 1);
                          }
                        });
                      },
                    ),
                  ),
                  // 월
                  Expanded(
                    flex: 2,
                    child: _buildWheel(
                      controller: _monthCtrl,
                      count: 12,
                      labelOf: (i) => "${i + 1}".padLeft(2, '0'),
                      onChanged: (i) {
                        setState(() {
                          _selectedMonth = i + 1;
                          final max = _daysInMonth(_selectedYear, _selectedMonth);
                          if (_selectedDay > max) {
                            _selectedDay = max;
                            _dayCtrl.jumpToItem(_selectedDay - 1);
                          }
                        });
                      },
                    ),
                  ),
                  // 일
                  Expanded(
                    flex: 2,
                    child: _buildWheel(
                      controller: _dayCtrl,
                      count: maxDay,
                      labelOf: (i) => "${i + 1}".padLeft(2, '0'),
                      onChanged: (i) => setState(() => _selectedDay = i + 1),
                    ),
                  ),
                ],
              ),
            ),

            Divider(color: Colors.white12, height: 1),
            SizedBox(height: 8),

            // ── 취소 / 선택 (오른쪽 정렬) ──
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      "취소",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: "NotoSansKR",
                        fontWeight: FontWeight.w700
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    if (_isValidDate()) {
                      Navigator.pop(
                        context,
                        DateTime(_selectedYear, _selectedMonth, _selectedDay),
                      );
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text(
                      "선택",
                      style: TextStyle(
                        color: _isValidDate() ? Colors.white : Colors.white30,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: "NotoSansKR",
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWheel({
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) labelOf,
    required ValueChanged<int> onChanged,
  }) {
    return CupertinoPicker.builder(
      scrollController: controller,
      itemExtent: 70, // 높이 키워서 대시 공간 확보
      diameterRatio: 100,
      squeeze: 1.0,
      selectionOverlay: Container(),
      onSelectedItemChanged: onChanged,
      childCount: count,
      itemBuilder: (context, index) {
        final isSelected = _isCurrent(controller, index);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(
              labelOf(index),
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontSize: isSelected ? 24 : 20,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontFamily: "M",
              ),
            ),
            SizedBox(height: 4),
            Text(
              "—",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ],
        );
      },
    );
  }

  bool _isCurrent(FixedExtentScrollController ctrl, int index) {
    try {
      return ctrl.selectedItem == index;
    } catch (_) {
      return false;
    }
  }
}