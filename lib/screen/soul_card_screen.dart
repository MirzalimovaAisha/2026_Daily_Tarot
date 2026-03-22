import 'dart:math';

import 'package:daily_tarot/components/bottom_action_button.dart';
import 'package:daily_tarot/components/clouds.dart';
import 'package:daily_tarot/components/default_background.dart';
import 'package:daily_tarot/controller/app.dart';
import 'package:daily_tarot/screen/my_soul_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/birth_date_picker_dialog.dart';

class SoulCardScreen extends StatefulWidget {
  const SoulCardScreen({super.key});

  @override
  State<SoulCardScreen> createState() => _SoulCardScreenState();
}

class _SoulCardScreenState extends State<SoulCardScreen> {
  DateTime? selectedDate;
  late SharedPreferences prefs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

  }

  // Future<void> moon()

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: DefaultBackground(
            child: Stack(
              children: [
                Column(
                  children: [
                    Transform.rotate(
                      angle: pi,
                      child: Clouds(),
                    ),
                    Spacer(),
                    Clouds()
                  ],
                ),
                Column(
                  children: [
                    Row(
                      children: [
                        IconButton(onPressed: () {
                          Navigator.of(context).pop();
                        }, icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white70,))
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Image.asset("assets/img/graphic.png", width: 60,),
                            Text(selectedDate != null ? "${selectedDate!.year}년 ${selectedDate!.month}월 ${selectedDate!.day}일" : "생년월일을 선택해주세요", style: TextStyle(fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w600, color: Colors.white),),
                            SizedBox(height: 20,),
                            soulCardPreview(),
                            SizedBox(height: 30,),
                            InkWell(
                              onTap: () => _showDatePicker(),
                              child: Container(
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.white60,

                                    ),
                                    borderRadius: BorderRadius.circular(100)
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                                  child: Row(
                                    children: [
                                      Text(selectedDate != null ? "${selectedDate!.year}년 ${selectedDate!.month}월 ${selectedDate!.day}일": "생년월일을 선택해주세요", style: TextStyle(color: Colors.white70, fontFamily: "NotoSansKR", fontSize: 14),),
                                      SizedBox(width: 10,),
                                      Icon(Icons.arrow_forward_ios_rounded,color: Colors.white70, size: 15,)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 40,),
                            BottomActionButton(title: "달 10개로 소울카드 찾기", onTap: () async{
                              if(selectedDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("생년월일을 선택해주세요!"))
                                );
                              } else {
                                if(AppController.cash < 10) {
                                  showDialog(context: context, builder: (context) {
                                    return AlertDialog(
                                      backgroundColor: Color(0xff340B57),
                                      title: Text("달 개수가 부족합니다", style: TextStyle(fontFamily: "M", fontWeight: FontWeight.w600, color: Colors.white, fontSize: 20),),
                                      content: Container(
                                        child: Row(
                                          children: [
                                            Image.asset("assets/img/moon.png", width: 24,),
                                            Text("달 충전 화면에서 달을 충전해주세요!", style: TextStyle(fontFamily: "NotoSansKR", fontWeight: FontWeight.w600, color: Colors.white),),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text("확인", style: TextStyle(fontFamily: "NotoSansKR", fontWeight: FontWeight.w600, color: Colors.white),))
                                      ],
                                    );
                                  },);
                                } else {
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  await prefs.setInt("cash", AppController.cash - 10);
                                  AppController.cash = prefs.getInt("cash")!;
                                  setState(() {

                                  });
                                  Navigator.of(context).pushAndRemoveUntil(PageRouteBuilder(pageBuilder: (context, animation, secondaryAnimation) {
                                    return MySoulCard(cardNum: cardNum(selectedDate!), birth: selectedDate!);
                                  }, transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    );
                                  },
                                  ), (route) => false,);
                                }

                              }


                            }, image: "assets/img/moon.png",),
                            SizedBox(height: 16,),
                            Text("소울카드에 사용되는 정보는", style: TextStyle(color: Colors.white60, fontFamily: "NotoSansKR", fontSize: 13),),
                            Text("카드 조합 용도 외에 사용되지 않습니다.", style: TextStyle(color: Colors.white60, fontFamily: "NotoSansKR", fontSize: 13),)
                          ],
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
        )
      ),
    );
  }

  int cardNum(DateTime selectedDate) {
    int sum = selectedDate.year + selectedDate.month + selectedDate.day;
    while(sum >= 10) {
      int ds = 0;

      while(sum > 0) {
        ds += sum % 10;
        sum ~/= 10;
      }
      sum = ds;
    }
    return sum;
  }
  
  Widget soulCardPreview() {
    return SizedBox(
      height: 300,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            children: [
              yellowText("소울 넘버"),
              standardText("는 생년월일의 숫자를 모두 더해")
            ],
          ),
          standardText("최종적인 한 자리 숫자로,"),
          standardText(" 당신의 핵심적인 에너지와 삶의 테마를 나타냅니다."),
          standardText("이 소울 넘버에 해당하는"),
          Row(
            children: [
              standardText("메이저 아르카나 타로 카드가 바로 "),
              yellowText("소울카드"),
              standardText("이며,")
            ],
          ),
          standardText("당신의 타고난 성격, 기질,"),
          standardText("그리고 삶의 목적을 상징합니다."),
          Row(
            children: [
              standardText("즉, 소울 넘버는 당신의 "),
              yellowText("영혼의 번호",),
              standardText("이고,"),
            ],
          ),
          standardText("소울 카드는 그 번호가 의미하는"),
          Row(
            children: [
              yellowText("영혼의 본질"),
              standardText("을 보여주는 상징인 셈입니다.")
            ],
          )
        ],
      ),
    );
  }

  void _showDatePicker() async {
    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) => BirthDatePickerDialog(initialDate: selectedDate),
    );

    if (result != null) {
      setState(() => selectedDate = result);
    }
  }

  Widget yellowText(String label) {
    return Text(label, style: TextStyle(color: Colors.yellow, fontFamily: "NotoSansKR", fontWeight: FontWeight.w700),);
  }

  Widget standardText(String label) {
    return Text(label, style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w600),);
  }
}
