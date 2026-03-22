import 'dart:math';

import 'package:daily_tarot/components/default_background.dart';
import 'package:flutter/material.dart';

import '../components/bottom_action_button.dart';
import '../components/clouds.dart';
import '../components/outlineButton.dart';
import '../model/tarot_card.dart';
import 'home_screen.dart';

class TarotResultScreen extends StatefulWidget {
  final TarotCard card;
  const TarotResultScreen({super.key, required this.card});

  @override
  State<TarotResultScreen> createState() => _TarotResultScreenState();
}

class _TarotResultScreenState extends State<TarotResultScreen> with TickerProviderStateMixin{
  late final AnimationController ac;
  bool showResult = false;

  String formatStorytelling(String text) {
    return text.replaceAll(".", ".\n\n");
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ac = AnimationController(vsync: this, duration: Duration(seconds: 1));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    ac.dispose();
    super.dispose();

  }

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
                      child: const Clouds(),
                    ),
                    const Spacer(),
                    const Clouds(),
                  ],
                ),
                AnimatedBuilder(
                  animation: ac,
                  builder: (context, child) {
                    return Opacity(
                      opacity: ac.value,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Image.asset("assets/img/graphic.png", width: 60)],
                      ),
                      Text("카드 풀이", style: TextStyle(color: Colors.white, fontFamily: "M", fontWeight: FontWeight.w700, fontSize: 18)),
                      SizedBox(height: 240),
                      SizedBox(
                          width: 290,
                          child: Text(formatStorytelling(widget.card.storytelling), style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontSize: 13, fontWeight: FontWeight.w500),)                    ),
                      Spacer(),
                      OutLineButton(title: "돌아가기", onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomeScreen(),), (route) => false,),),
                      Spacer()
                    ],
                  ),
                ),
                AnimatedBuilder(
                  animation: ac,
                  builder: (context, child) {
                    return IgnorePointer(
                      ignoring: ac.value == 1.0,
                      child: child,
                    );
                  },
                  child: AnimatedBuilder(
                    animation: ac,
                    builder: (context, _) {
                      final t = Curves.easeInOut.transform(ac.value);
                      return Stack(
                        children: [

                          // 배경 + 상단 텍스트 → 사라짐
                          Opacity(
                            opacity: 1 - t,
                            child: DefaultBackground(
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
                                        SizedBox(height: 30),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [Image.asset("assets/img/graphic.png", width: 60)],
                                        ),
                                        Text("아래의 타로카드를 선택하셨군요\n결과를 확인해보세요",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: Colors.white, fontFamily: "M", fontWeight: FontWeight.w700, fontSize: 18)),
                                        SizedBox(height: 70),
                                      ],
                                    ),
                                  ],
                                ),
                            )
                          ),

                          // 카드 + 이름 → 위로 올라가면서 작아짐
                          Positioned(
                            top: 200 - (70 * t),  // 위로 올라감
                            left: 0, right: 0,
                            child: Column(
                              children: [
                                SizedBox(
                                  width: 160 - (60* t), height: 260 - (100 * t),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20 - (10 * t)),
                                    child: Image.asset(widget.card.image, fit: BoxFit.cover),
                                  ),
                                ),
                                SizedBox(height: 10,),
                                Padding(
                                  padding: EdgeInsets.only(top: 18 - (18 * ac.value)),
                                  child: Text("${widget.card.number}. ${widget.card.name}",
                                      style: TextStyle(color: Colors.white, fontFamily: "M", fontSize: 18, fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ),

                          // 결과 확인 버튼 → 사라짐
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Opacity(
                              opacity: 1 - t,
                              child: Padding(
                                padding: EdgeInsets.only(bottom: 100),
                                child: BottomActionButton(title: "결과 확인", onTap: () {
                                  ac.forward();
                                }),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
        )
      ),
    );
  }
}
