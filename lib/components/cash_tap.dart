import 'package:daily_tarot/controller/app.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CashTap extends StatefulWidget {
  final int moon;
  final String discount;
  final String price;
  final VoidCallback changed;
  const CashTap({super.key, required this.moon, required this.discount, required this.price, required this.changed});

  @override
  State<CashTap> createState() => _CashTapState();
}
class _CashTapState extends State<CashTap> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  Future<void> cashPlus(int moon) async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt("cash", AppController.cash + moon);
    AppController.cash = prefs.getInt("cash")!;
    setState(() {

    });
  }

  void showSnackBar(BuildContext context, int moon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("달 ${moon.toString()}개가 추가되었습니다!"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: () async {
          await cashPlus(widget.moon);
          showSnackBar(context, widget.moon);
          widget.changed();
        },
        child: SizedBox(
          width: 350,
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset("assets/img/moon.png", width: 50,),
                  SizedBox(width: 15,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("달 ${widget.moon.toString()}개", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontSize: 18, fontWeight: FontWeight.w500),),
                      Text("약 ${widget.discount}원 할인", style: TextStyle(color: Colors.yellow),)
                    ],
                  ),
                  Spacer(),
                  Text("${widget.price}원", style: TextStyle(color: Colors.white, fontFamily: "NotoSansKR", fontSize: 18, fontWeight: FontWeight.w500),),
                  SizedBox(width: 10,)
                ],
              ),
              // SizedBox(height: 4,),
              // Container(width: 350, height: 1, color: Colors.white38,)
            ],
          ),
        ),
      );
  }
}
