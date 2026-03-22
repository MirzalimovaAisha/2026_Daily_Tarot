import 'dart:math';

import 'package:daily_tarot/components/cash_tap.dart';
import 'package:daily_tarot/components/clouds.dart';
import 'package:daily_tarot/components/default_background.dart';
import 'package:daily_tarot/controller/app.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  void refreshCash() {
    setState(() {

    });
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
                      child: Clouds(),
                    ),
                    Spacer(),
                    Clouds()
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(onPressed: () {
                          Navigator.of(context).pop();
                        }, icon: Icon(Icons.arrow_back_ios_rounded), color: Colors.white70,),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Image.asset("assets/img/graphic.png", width: 60,),
                            Text("달 충전", style: TextStyle(color: Colors.white, fontSize: 18, fontFamily: "M", fontWeight: FontWeight.w600),),
                            SizedBox(height: 20,),
                            Text("현재 보유중인 달", style: TextStyle(fontSize: 18, fontFamily: "NotoSansKR", fontWeight: FontWeight.w500, color: Colors.white),),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Image.asset("assets/img/moon.png", width: 30,),
                                Text(AppController.cash.toString(), style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontWeight: FontWeight.w800, fontSize: 18),)
                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Column(
                              children: [
                                CashTap(moon: 25, discount: "750", price: "5,500", changed: () => refreshCash(),),
                                line(),
                                CashTap(moon: 50, discount: "2,600", price: "9,900", changed: () => refreshCash(),),
                                line(),
                                CashTap(moon: 75, discount: "4,750", price: "14,000", changed: () => refreshCash(),),
                                line(),
                                CashTap(moon: 100, discount: "8,000", price: "17,00", changed: () => refreshCash(),),
                                line(),
                                CashTap(moon: 200, discount: "17,000", price: "33,000", changed: () => refreshCash(),),
                                line(),
                                CashTap(moon: 350, discount: "32,500", price: "55,000", changed: () => refreshCash(),),
                              ],
                            )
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

  Widget line() {
    return Column(
      children: [
        SizedBox(height: 5,),
        Container(width: 350, height: 1,color: Colors.white24,),
        SizedBox(height: 5,),
      ],
    );
  }
}
