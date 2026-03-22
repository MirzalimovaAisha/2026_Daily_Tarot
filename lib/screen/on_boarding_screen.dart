import 'package:daily_tarot/components/bottom_action_button.dart';
import 'package:daily_tarot/components/default_background.dart';
import 'package:daily_tarot/components/outlineButton.dart';
import 'package:daily_tarot/screen/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class CalendarCellData {
  final DateTime date;
  final bool isCurrentMonth;

  CalendarCellData({
    required this.date,
    required this.isCurrentMonth,
  });
}

class _OnBoardingScreenState extends State<OnBoardingScreen> with TickerProviderStateMixin {
  late TabController tabController;
  late final AnimationController ac;
  late final CurvedAnimation ca;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final cloudOffsets = [
    Offset(180, -50), Offset(-200, -40), Offset(250, 0),
    Offset(-190, 25), Offset(170, 50),
  ];
  // ============= 코드 추가 ===============
  final _formKey = GlobalKey<FormState>();
  // -------------------------------------

  String selectedGender = '';
  DateTime? selectedBirthDate;

  bool isAm = true;
  int? selectedHour;
  int? selectedMinute;
  bool unknownTime = false;

  bool _isSelectingHour = true;
  int _tempHour = 9;
  int _tempMinute = 0;


  int to24Hour(int hour12, bool isAm) {
    if (isAm) {
      return hour12 == 12 ? 0 : hour12;
    } else {
      return hour12 == 12 ? 12 : hour12 + 12;
    }
  }

  void _handleDialTouch(Offset localPosition, double dialSize) {
    final center = Offset(dialSize / 2, dialSize / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    if (dx * dx + dy * dy < 20 * 20) return;

    double angle = math.atan2(dx, -dy);
    if (angle < 0) angle += 2 * math.pi;

    if (_isSelectingHour) {
      int hour = (angle / (2 * math.pi) * 12).round();
      if (hour == 0) hour = 12;
      setState(() => _tempHour = hour);
    } else {
      int minute = (angle / (2 * math.pi) * 60).round() % 60;
      minute = ((minute + 2) ~/ 5) * 5;
      if (minute == 60) minute = 0;
      setState(() => _tempMinute = minute);
    }
  }

  void _handleDialTouchEnd() {
    if (_isSelectingHour) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) setState(() => _isSelectingHour = false);
      });
    } else {
      setState(() {
        unknownTime = false;
        selectedHour = _tempHour;
        selectedMinute = _tempMinute;
      });
      Future.delayed(Duration(milliseconds: 300), () {
        if(mounted) moveToPage(6);
      },);
    }
  }

  String get formattedBirthDate {
    if (selectedBirthDate == null) return '생년월일을 선택해주세요';
    final d = selectedBirthDate!;
    return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
  }

  String get formattedBirthTime {
    if (unknownTime) return '잘 모르겠어요';
    // selectedHour = isAm ? selectedHour : selectedHour!;
    if (selectedHour == null || selectedMinute == null) {
      return '태어난 시간을 선택해주세요';
    }
    final hour24 = to24Hour(selectedHour!, isAm);
    return "${hour24.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}";
  }


  int calendarYear = DateTime.now().year;
  int calendarMonth = DateTime.now().month;

  List<CalendarCellData> buildCalendarDays(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);

    final startWeekday = firstDay.weekday % 7; // 일요일 시작
    final totalDays = lastDay.day;

    final prevMonthLastDay = DateTime(year, month, 0).day;

    final List<CalendarCellData> days = [];

    // 이전 달 날짜 채우기
    for (int i = 0; i < startWeekday; i++) {
      final day = prevMonthLastDay - startWeekday + i + 1;
      days.add(
        CalendarCellData(
          date: DateTime(year, month - 1, day),
          isCurrentMonth: false,
        ),
      );
    }

    // 현재 달 날짜 채우기
    for (int day = 1; day <= totalDays; day++) {
      days.add(
        CalendarCellData(
          date: DateTime(year, month, day),
          isCurrentMonth: true,
        ),
      );
    }

    // 다음 달 날짜 채우기
    int nextDay = 1;
    while (days.length % 7 != 0) {
      days.add(
        CalendarCellData(
          date: DateTime(year, month + 1, nextDay),
          isCurrentMonth: false,
        ),
      );
      nextDay++;
    }

    return days;
  }

  bool isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> showYearMonthPicker() async {
    int tempYear = calendarYear;
    int tempMonth = calendarMonth;

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xff2D1248),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: 320,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    '연도 / 월 선택',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontFamily: "M",
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: ListWheelScrollView.useDelegate(
                            itemExtent: 44,
                            perspective: 0.003,
                            controller: FixedExtentScrollController(
                              initialItem: tempYear - 1900,
                            ),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempYear = 1900 + index;
                              });
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: 201,
                              builder: (context, index) {
                                final year = 1900 + index;
                                final selected = year == tempYear;
                                return Center(
                                  child: Text(
                                    '$year년',
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : Colors.white54,
                                      fontSize: selected ? 22 : 18,
                                      fontWeight: selected
                                          ? FontWeight.w900
                                          : FontWeight.w500,
                                      fontFamily: "M"
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListWheelScrollView.useDelegate(
                            itemExtent: 44,
                            perspective: 0.003,
                            controller: FixedExtentScrollController(
                              initialItem: tempMonth - 1,
                            ),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempMonth = index + 1;
                              });
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              childCount: 12,
                              builder: (context, index) {
                                final month = index + 1;
                                final selected = month == tempMonth;
                                return Center(
                                  child: Text(
                                    '$month월',
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : Colors.white54,
                                      fontSize: selected ? 22 : 18,
                                      fontWeight: selected
                                          ? FontWeight.w900
                                          : FontWeight.w500,
                                      fontFamily: "M"
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xff2D1248),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          setState(() {
                            calendarYear = tempYear;
                            calendarMonth = tempMonth;
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('확인', style: TextStyle(fontFamily: "NotoSansKR", fontWeight: FontWeight.w700),),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void moveToPage(int index) {
    tabController.animateTo(index);
  }

  double intervalValue(double start, double end) {
    final t = ((ca.value - start) / (end - start)).clamp(0.0, 1.0);
    return Curves.easeOut.transform(t);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final now = DateTime.now();
    calendarYear = now.year;
    calendarMonth = now.month;
    ac = AnimationController(vsync: this, duration: Duration(seconds: 5))..forward();
    ca = CurvedAnimation(parent: ac, curve: Curves.easeInOutCirc);
    tabController = TabController(length: 7, vsync: this);
    tabController.addListener(() {
      setState(() {
        if (!tabController.indexIsChanging && tabController.index == 5) {
          _isSelectingHour = true;
          if (selectedHour != null) _tempHour = selectedHour!;
          if (selectedMinute != null) _tempMinute = selectedMinute!;
        }
      });
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    tabController.dispose();
    nameController.dispose();
    ageController.dispose();
    ac.dispose();
    super.dispose();

  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(

      child: Scaffold(
        // ================ 수정(추가 코드) ====================
        resizeToAvoidBottomInset: false,
        // ---------------------------------------------------

        body: DefaultBackground(
          child: Stack(
            children: [
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      AnimatedBuilder(
                        animation: ca,
                        child: Image.asset("assets/img/moon.png", width: 130),
                        builder: (context, child) {
                          final value = intervalValue(0.0, 0.35);

                          return Transform.translate(
                            offset: Offset(-20 * (1 - value), -20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  Stack(
                    children: [
                      ...cloudOffsets.map((o) => AnimatedBuilder(
                        animation: ca,
                        child: Image.asset("assets/img/cloud.png", width: 240),
                        builder: (context, child) {
                          final value = intervalValue(0.1, 0.45);
                          return Transform.translate(
                            offset: Offset(o.dx - (o.dx.sign * 90 * value), o.dy),
                            child: Opacity(opacity: .7 * value, child: child),
                          );
                        },
                      )),
                    ]
                  ),
                ],
              ),
              Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: TabBarView(
                            controller: tabController,
                            physics: NeverScrollableScrollPhysics(),
                            children: [
                              buildIntroPage(),
                              buildNamePage(),
                              buildAgePage(),
                              buildGenderPage(),
                              buildBirthDatePage(),
                              buildBirthTimePage(),
                              buildConfirmPage(),
                            ]
                        ),
                      ),
                    ],
                  ),

                ],
              ),
              Align(
                alignment: AlignmentGeometry.bottomCenter,
                child: Row(
                  children: List.generate(5, (index) => Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          color: tabController.index == 0 || tabController.index == 6 ? Colors.transparent : (tabController.index-1 >= index ? Colors.white : Colors.grey)
                      ),
                      height: 10,
                    ),
                  ),),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget logoAndTitle (String title) {
    return Column(
      children: [
        Image.asset("assets/img/Daily Tarot.png", width: 210,),
        SizedBox(height: 10,),
        Image.asset("assets/img/graphic.png", width: 48,),
        SizedBox(height: 10,),
        Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontFamily: "M", fontWeight: FontWeight.w700),),
      ],
    );
  }





  Widget genderButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isSelected = selectedGender == label;

    return InkWell(
      onTap: onTap,
      child: Container(
        width: 90,
        height: 90,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white54,
            width: 2,
          ),
          color: isSelected ? Colors.white.withAlpha(30) : Colors.transparent,
        ),
        child: SvgPicture.asset(icon),

      ),
    );
  }

  Widget choiceChip(String text, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: selected ? Colors.white : Colors.white24,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? const Color(0xff340B57) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget infoBox(String title, String value, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white),

          ),
          child: Row(

            children: [
              Text(
                "$title: ",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              Expanded(
                child: Text(
                  value,
                
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildIntroPage() {
    return AnimatedBuilder(
      animation: ca,
      builder: (context, child) {
        final logoValue = intervalValue(0.2, 0.5);
        final titleValue = intervalValue(0.35, 0.7);
        final buttonValue = intervalValue(0.55, 1.0);

        return Column(
          children: [
            const Spacer(),

            Transform.translate(
              offset: Offset(0, 20 * (1 - logoValue)),
              child: Opacity(
                opacity: logoValue,
                child: Column(
                  children: [
                    Image.asset("assets/img/Daily Tarot.png", width: 250),
                    const SizedBox(height: 10),
                    Image.asset("assets/img/graphic.png", width: 48),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            Transform.translate(
              offset: Offset(0, 16 * (1 - titleValue)),
              child: Opacity(
                opacity: titleValue,
                child: const Text(
                  "운명을 엿볼 시간이에요.",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: "M"
                  ),
                ),
              ),
            ),

            const SizedBox(height: 150),

            Transform.translate(
              offset: Offset(0, 24 * (1 - buttonValue)),
              child: Opacity(
                opacity: buttonValue,
                child: BottomActionButton(
                  title: "시작하기",
                  onTap: () => moveToPage(1),
                ),
              ),
            ),

            const Spacer(),
          ],
        );
      },
    );
  }

  Widget buildNamePage() {
    return Column(
      children: [
        SizedBox(height: 130,),
        logoAndTitle("이름을 입력해주세요."),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Form(
            // ============ 코드 추가 ============
            // key: _formKey,
            // ---------------------
            autovalidateMode: AutovalidateMode.onUnfocus,
            child: TextFormField(
              controller: nameController,
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "이름을 입력해주세요.",
                hintStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.white54),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.red),
                ),
              ),

              // ================== 수정 ====================
              validator: (value) { if (value!.isEmpty) { return "이름 항목에 이름을 입력해주세요."; } if (value.length < 2 || value.length > 20) { return "이름은 2자 이상 20자 이하로 입력 가능합니다."; } moveToPage(2); return null; },
              //===============================================
            ),
          ),
        ),
        const Spacer(),
        OutLineButton(
          title: '이전',
          onTap: () => moveToPage(0),
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget buildAgePage() {
    return Column(
      children: [
        SizedBox(height: 130,),
        logoAndTitle("나이를 입력해주세요."),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Form(
            autovalidateMode: AutovalidateMode.onUnfocus,
            child: TextFormField(
              inputFormatters: [
                // ================= 코드 추가 (숫자만 입력가능) ===============
                FilteringTextInputFormatter.digitsOnly,
                // ---------------------------------------------------------
                LengthLimitingTextInputFormatter(3)
              ],
              controller: ageController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "나이를 입력해주세요.",
                hintStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.white54),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.red)
                )
              ),
              validator: (value) {
                if(value!.isEmpty) {
                  return "나이를 입력해주세요.";
                }
                if(int.tryParse(value) == null) {
                  return "나이 항목에는 숫자만 입력 가능합니다.";
                }
                moveToPage(3);
                return null;
              },
            ),
          ),
        ),
        const Spacer(),
        OutLineButton(
          title: '이전',
          onTap: () => moveToPage(1),
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget buildGenderPage() {
    return Column(
      children: [
        SizedBox(height: 130,),
        logoAndTitle("성별을 선택해주세요."),
        const SizedBox(height: 64),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            genderButton(
              icon: "assets/icons/female_24dp_E3E3E3_FILL0_wght100_GRAD0_opsz24.svg",
              label: "여성",
              onTap: () {
                setState(() {
                  selectedGender = "여성";
                });
                moveToPage(4);
              },
            ),
            const SizedBox(width: 20),
            genderButton(
              icon: "assets/icons/male_24dp_E3E3E3_FILL0_wght100_GRAD0_opsz24.svg",
              label: "남성",
              onTap: () {
                setState(() {
                  selectedGender = "남성";
                });
                moveToPage(4);
              },
            ),
          ],
        ),
        const Spacer(),
        OutLineButton(
          title: '이전',
          onTap: () => moveToPage(2),
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget buildBirthDatePage() {
    final days = buildCalendarDays(calendarYear, calendarMonth);

    return Column(
      children: [
        SizedBox(height: 130,),
        logoAndTitle("태어난 날짜를 입력해주세요."),
        const SizedBox(height: 20),

        InkWell(
          onTap: showYearMonthPicker,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$calendarYear.${calendarMonth.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontFamily: "M",
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 28,
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 12,
              crossAxisSpacing: 6,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final cell = days[index];
              final date = cell.date;

              final isSelected = selectedBirthDate != null &&
                  isSameDate(selectedBirthDate!, date);

              return InkWell(
                borderRadius: BorderRadius.circular(100),
                onTap: cell.isCurrentMonth
                    ? () {
                  setState(() {
                    selectedBirthDate = date;
                  });
                  moveToPage(5);
                }
                    : null,
                child: Center(
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? Colors.white : Colors.transparent,
                    ),
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xff340B57)
                            : Colors.white.withValues(alpha: cell.isCurrentMonth ? 1 : 0.25),
                        fontFamily: "M",
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),
        OutLineButton(
          title: '이전',
          onTap: () => moveToPage(3),
        ),
      ],
    );
  }

  Widget buildBirthTimePage() {
    const double dialSize = 220;

    return Column(
      children: [
        const SizedBox(height: 130),
        logoAndTitle("태어난 시간을 입력해주세요."),
        const SizedBox(height: 24),

        // ── 시간 표시 (09 : 00  AM/PM) ──
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 시(hour) 박스
            GestureDetector(
              onTap: () => setState(() => _isSelectingHour = true),
              child: Container(
                width: 60, height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isSelectingHour ? Colors.white : Colors.white38,
                    width: _isSelectingHour ? 1.5 : 1,
                  ),
                  color: _isSelectingHour ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
                ),
                child: Text(
                  _tempHour.toString().padLeft(2, '0'),
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontFamily: "M", fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(':', style: TextStyle(color: Colors.white, fontSize: 28, fontFamily: "M", fontWeight: FontWeight.w700)),
            ),

            // 분(minute) 박스
            GestureDetector(
              onTap: () => setState(() => _isSelectingHour = false),
              child: Container(
                width: 60, height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: !_isSelectingHour ? Colors.white : Colors.white38,
                    width: !_isSelectingHour ? 1.5 : 1,
                  ),
                  color: !_isSelectingHour ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
                ),
                child: Text(
                  _tempMinute.toString().padLeft(2, '0'),
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontFamily: "M", fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // AM/PM 토글
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white54),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => isAm = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isAm ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                      ),
                      child: Text('AM',
                          style: TextStyle(
                              color: isAm ? Colors.white : Colors.white54,
                              fontSize: 12, fontFamily: "M", fontWeight: FontWeight.w700)),
                    ),
                  ),
                  Container(height: 0.5, width: 36, color: Colors.white54),
                  GestureDetector(
                    onTap: () => setState(() => isAm = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: !isAm ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(5)),
                      ),
                      child: Text('PM',
                          style: TextStyle(
                              color: !isAm ? Colors.white : Colors.white54,
                              fontSize: 12, fontFamily: "M", fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // ── 시계 다이얼 ──
        GestureDetector(
          onPanUpdate: (d) => _handleDialTouch(d.localPosition, dialSize),
          onPanEnd: (_) => _handleDialTouchEnd(),
          onTapUp: (d) {
            _handleDialTouch(d.localPosition, dialSize);
            _handleDialTouchEnd();
          },
          child: SizedBox(
            width: dialSize,
            height: dialSize,
            child: CustomPaint(
              size: const Size(dialSize, dialSize),
              painter: _ClockDialPainter(
                isHourMode: _isSelectingHour,
                selectedValue: _isSelectingHour ? _tempHour : _tempMinute,
              ),
            ),
          ),
        ),

        const Spacer(),

        // ── 하단 버튼 ──
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutLineButton(title: '이전', onTap: () => moveToPage(4)),
            const SizedBox(width: 12),
            OutLineButton(
              title: '잘 모르겠어요',
              onTap: () {
                setState(() {
                  unknownTime = true;
                  selectedHour = null;
                  selectedMinute = null;
                });
                moveToPage(6);
              },
            ),
          ],
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget buildConfirmPage() {
    return Column(
      children: [
        SizedBox(height: 130,),
        logoAndTitle("입력한 정보가 맞는지 확인해주세요."),
        const SizedBox(height: 20),
        infoBox("이름", nameController.text, () => moveToPage(1)),

        Padding(
          padding: EdgeInsets.symmetric(vertical: 6, horizontal: 50),
          child: Row(

            children: [
              Expanded(
                child: InkWell(
                  onTap: () => moveToPage(2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: Colors.white)
                    ),
                    child: Text("나이: ${ageController.text}", style: TextStyle(
                        color: Colors.white,
                        fontSize: 16
                    ),),
                  ),
                ),
              ),
              SizedBox(width: 15,),
              InkWell(
                onTap: () => moveToPage(3),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.white)
                  ),
                  child: Icon(selectedGender == '남성' ? Icons.male : Icons.female, color: Colors.white, size: 40,),
                ),
              ),
            ],
          ),
        ),
        // infoBox("성별", selectedGender, () => moveToPage(3)),
        infoBox("생년월일", formattedBirthDate, () => moveToPage(4)),
        infoBox("태어난 시간", formattedBirthTime, () => moveToPage(5)),
        const SizedBox(height: 40),
        BottomActionButton(
          title: "시작하기",
          onTap: () {
            // Navigator.pushAndRemoveUntil(context, CupertinoDialogRoute(builder: (context) => HomeScreen(), context: context), (route) => false,);
            // Navigator.push(context, CupertinoRoute(builder: (context) => HomeScreen(), context: context));
            // Navigator.of(context(CupertinoPageRoute(builder: (context) => HomeScreen(),));
          },
        ),
        const Spacer(),
      ],
    );
  }


}

class _ClockDialPainter extends CustomPainter {
  final bool isHourMode;
  final int selectedValue;

  _ClockDialPainter({
    required this.isHourMode,
    required this.selectedValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final numberRadius = radius - 28;

    // 테두리
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // 선택된 값의 각도 계산
    double selectedAngle;
    if (isHourMode) {
      selectedAngle = (selectedValue % 12) / 12 * 2 * math.pi;
    } else {
      selectedAngle = selectedValue / 60 * 2 * math.pi;
    }

    final handX = center.dx + numberRadius * math.sin(selectedAngle);
    final handY = center.dy - numberRadius * math.cos(selectedAngle);

    // 시계 바늘 (중심 → 선택 위치)
    canvas.drawLine(
      center,
      Offset(handX, handY),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5,
    );

    // 중심 점
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);

    // 숫자 그리기
    if (isHourMode) {
      for (int i = 1; i <= 12; i++) {
        final angle = i / 12 * 2 * math.pi;
        final x = center.dx + numberRadius * math.sin(angle);
        final y = center.dy - numberRadius * math.cos(angle);
        final isSelected = i == selectedValue;

        if (isSelected) {
          canvas.drawCircle(Offset(x, y), 18, Paint()..color = Colors.white);
        }

        final tp = TextPainter(
          text: TextSpan(
            text: '$i',
            style: TextStyle(
              color: isSelected ? const Color(0xff340B57) : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
      }
    } else {
      // 분: 5분 간격으로 숫자 표시 (0, 5, 10, ..., 55)
      for (int i = 0; i < 12; i++) {
        final minuteVal = i * 5;
        final angle = i / 12 * 2 * math.pi;
        final x = center.dx + numberRadius * math.sin(angle);
        final y = center.dy - numberRadius * math.cos(angle);
        final isSelected = minuteVal == selectedValue;

        if (isSelected) {
          canvas.drawCircle(Offset(x, y), 18, Paint()..color = Colors.white);
        }

        final tp = TextPainter(
          text: TextSpan(
            text: minuteVal.toString().padLeft(2, '0'),
            style: TextStyle(
              color: isSelected ? const Color(0xff340B57) : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
      }

      // 선택된 분이 5의 배수가 아닌 경우 바늘 끝에 작은 원 표시
      if (selectedValue % 5 != 0) {
        canvas.drawCircle(Offset(handX, handY), 18, Paint()..color = Colors.white);
        final tp = TextPainter(
          text: TextSpan(
            text: selectedValue.toString().padLeft(2, '0'),
            style: const TextStyle(color: Color(0xff340B57), fontSize: 14, fontWeight: FontWeight.w600),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(handX - tp.width / 2, handY - tp.height / 2));
      }
    }

  }

  @override
  bool shouldRepaint(covariant _ClockDialPainter old) {
    return old.isHourMode != isHourMode || old.selectedValue != selectedValue;
  }
}