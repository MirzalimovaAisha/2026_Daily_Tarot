import 'package:flutter/material.dart';

class Clouds extends StatelessWidget {
  const Clouds({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned(right: 0, child: Image.asset("assets/img/cloud.png", width: 220,)),
          Positioned(left: -20, top: 20, child: Image.asset("assets/img/cloud.png", width: 220,)),
          Positioned(right: -30, top: 50,child: Image.asset("assets/img/cloud.png", width: 220,)),
          Positioned(left: -10, top: 60, child: Image.asset("assets/img/cloud.png", width: 220,)),
          Positioned(right: 10,top: 100,child: Image.asset("assets/img/cloud.png", width: 220,)),
        ],
      ),
    );
  }
}
