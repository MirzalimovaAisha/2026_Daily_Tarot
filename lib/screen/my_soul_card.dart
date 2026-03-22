import 'dart:math';
import 'package:daily_tarot/controller/app.dart';
import 'package:daily_tarot/screen/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MySoulCard extends StatefulWidget {
  final int cardNum;
  final DateTime birth;
  const MySoulCard({super.key, required this.cardNum, required this.birth});

  @override
  State<MySoulCard> createState() => _MySoulcardtate();
}

class _MySoulcardtate extends State<MySoulCard> with TickerProviderStateMixin {
  late final year = widget.birth.year;
  late final month = widget.birth.month;
  late final day = widget.birth.day;
  late final AnimationController _ctrl;

  late final card = AppController.soulCard[widget.cardNum-1];
  // late final cards = AppController.soulCard[5];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _ctrl = AnimationController(duration: Duration(seconds: 1), vsync: this);


    Future.delayed(Duration(seconds: 1), () => _ctrl.forward(),);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _ctrl.dispose();
  }
  String formatStorytelling(String text) {
    return text.replaceAll('. ', '.\n');
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(animation: _ctrl, builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        return Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
             color: Colors.black,
              child: Column(
                children: [
                  SizedBox(height: 60,),
                  Row(
                    children: [
                      SizedBox(
                        width: 170,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset("assets/img/graphic.png", width: 60,),
                            Text("$year년 $month월 $day일생,", style: TextStyle(fontFamily: "M", fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),),
                            SizedBox(height: 30,),
                            Text("당신의 소울카드는",style: TextStyle(fontFamily: "M", fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),),
                            SizedBox(height: 10,),
                            Text("${card.name} 입니다.", style: TextStyle(fontFamily: "M", fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),)
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 70,),
                  SizedBox(
                    width: 360,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          formatStorytelling(card.storytelling),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: "M",
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 16,
                            height: 2.0,
                          ),
                        ),
                      ],
                    ),
                  )

                ],
              ),
            ),
            Opacity(
              opacity: 1-_ctrl.value,
              child: Container(
                color: Colors.black,
                child: Column(
                  children: [
                    SizedBox(height: 50,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset("assets/img/graphic.png", width: 60,),
                      ],
                    ),
                    Text(card.name, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600,  fontFamily: "M"),)
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.lerp(Alignment.center, Alignment(-0.8, -0.8), t)!,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(t * 2 * pi),
                child: SizedBox(
                  width: 260 * (1 - t * 0.5),
                  height: 370 * (1 - t * 0.5),
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(30 * (1 - t * 0.5)),
                    child: Image.asset(card.image,fit: BoxFit.cover,),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 28),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white60, width: 1)
                  ),
                  child: IconButton(onPressed: () {
                    // Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => HomeScreen(),), (route) => false,);
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => HomeScreen(),), (route) => false,);
                  }, icon: Icon(Icons.close_sharp, color: Colors.white60, size: 30,)),
                ),
              ),
            )
          ],
        );
      },),
    );
  }
}
