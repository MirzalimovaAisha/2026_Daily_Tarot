import 'dart:math';

import 'package:daily_tarot/components/default_background.dart';
import 'package:daily_tarot/controller/app.dart';
import 'package:daily_tarot/screen/soul_card_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/clouds.dart';
import 'cash_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SharedPreferences prefs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadNum();

  }

  Future<void> loadNum () async {
    prefs = await SharedPreferences.getInstance();
    AppController.cash = prefs.getInt("cash") ?? 0;
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: DefaultBackground(
            child: ListView(
              children: [
                Stack(
                  children: [
                    Column(
                      children: [
                        Transform.rotate(
                            angle: pi,
                            child: Clouds()
                        ),
                        SizedBox(height: 800,),
                        Clouds()
                      ],
                    ),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () => Navigator.of(context).push(CupertinoPageRoute(builder: (context) => CashScreen(),)),
                              child: Padding(
                                padding: EdgeInsets.only(right: 20, top: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Image.asset("assets/img/moon.png", width: 40,),
                                    Text(AppController.cash.toString(),
                                      style: TextStyle(color: Colors.white,
                                          fontFamily: "NotoSansKR",
                                          fontWeight: FontWeight.w800),)
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.only(top: 40, bottom: 20),
                          child: Column(
                            children: [
                              Image.asset("assets/img/Daily Tarot.png", width: 220,),
                              Image.asset("assets/img/graphic.png", width: 70,),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.of(context).push(CupertinoPageRoute(builder: (context) => SoulCardScreen(),)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                  padding: EdgeInsets.only(left: 20),
                                  child: Text("Daily Tarot Soul Card", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w700),)
                              ),
                              Stack(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Container(
                                      decoration: BoxDecoration(
                                          boxShadow: [
                                            BoxShadow(
                                                color: Colors.white10,
                                                blurRadius: 10,
                                                offset: Offset(5, 5)
                                            )
                                          ]
                                      ),
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(20),
                                          child: Image.asset("assets/img/daily_tarot_soul_card.png")
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(right: 30, top: 74),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Text("Soul Card", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w700),textAlign: TextAlign.end,),
                                        Text("운명적인 나만의 데일리 카드!", style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: "M", fontWeight: FontWeight.w600),textAlign: TextAlign.end),
                                        Text("매일 하루를 카운셀링 받으세요.", style: TextStyle(color: Colors.white, fontSize: 15, fontFamily: "M", fontWeight: FontWeight.w600),textAlign: TextAlign.end),
                                      ],
                                    ),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                        SizedBox(height: 20,),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text("Daily Tarot List", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w700),)
                            ),
                            SizedBox(height: 10,),
                            SizedBox(
                              height: 200,
                              child: ListView(
                                padding: EdgeInsets.only(right: 30),
                                scrollDirection: Axis.horizontal,
                                children: [
                                  SizedBox(width: 20,),
                                  InkWell(
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("서비스를 준비 중입니다!"),
                                          duration: Duration(seconds: 1),
                                        ),

                                      );

                                      // Navigator.of(context).push(MaterialPageRoute(builder: (context) => LovesTarotScreen(),));
                                    },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                            borderRadius: BorderRadiusGeometry.circular(20),
                                            child: Image.asset("assets/img/love_tarot.png")
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(left: 10, top: 120),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text("인연 타로", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "NotoSansKR", fontWeight: FontWeight.w800),),
                                              Text("지금은 힘들지만 그래도,", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w500, fontSize: 13),),
                                              Text("그 사람과 인연이 될 수 있을까?", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w500, fontSize: 13),)
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 20,),
                                  InkWell(
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("서비스를 준비 중입니다!"), duration: Duration(seconds: 1),)
                                      );
                                      // Navigator.of(context).pushAndRemoveUntil(CupertinoPageRoute(builder: (context) => FruitScreen(),), (route) => false,);
                                    },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                            borderRadius: BorderRadius.circular(20),
                                            child: Image.asset("assets/img/fruit_tarot.png")
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(left: 10, top: 120),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text("열매 타로", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "NotoSansKR", fontWeight: FontWeight.w800),),
                                              Text("지금 생각하고 있는 일은,", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w500, fontSize: 13),),
                                              Text("어떤 결과로 이어질까?", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w500, fontSize: 13),)
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 30,),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text("Daily Master", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w700),)
                            ),
                            SizedBox(height: 10,),
                            InkWell(
                              onTap: () {
                                launchUrl(Uri.parse("https://ko.wikipedia.org/wiki/타로"));
                              },
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: Stack(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(20),
                                          child: Image.asset("assets/img/daily_master.png", fit: BoxFit.fill,)
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(top: 30, left: 20),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text("당신만을 위한 상담", style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: "M", fontWeight: FontWeight.w700),),
                                          Text("당신을 위해 모인 '데일리마스터'와", style: TextStyle(color: Colors.white, fontSize: 16,fontFamily: "M", fontWeight: FontWeight.w600),),
                                          Text("직접 이야기를 나누어 보세요.", style: TextStyle(color: Colors.white, fontSize: 16,fontFamily: "M", fontWeight: FontWeight.w600),)
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        SizedBox(height: 70,)
                      ],
                    )
                  ],
                )
              ],
            )
        )
      ),
    );
  }

}
