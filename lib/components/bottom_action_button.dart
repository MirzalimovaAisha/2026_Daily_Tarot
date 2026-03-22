import 'package:flutter/material.dart';

class BottomActionButton extends StatelessWidget {
  final String? image;
  final String title;
  final VoidCallback onTap;
  const BottomActionButton({super.key, required this.title, required this.onTap, this.image});

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              gradient: LinearGradient(
                begin: const Alignment(-5, -5),
                end: Alignment.centerRight,
                colors: [Colors.yellow.shade200, const Color(0xff2A0050)],
              ),
              boxShadow: [
                BoxShadow(color: Colors.yellow.shade200, offset: Offset(0, 4), blurRadius: 10, spreadRadius: -8)
              ]
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if(image != null)
                Image.asset(image!, width: 40,),
              SizedBox(width: 5,),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: "M",
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              if(image == null)
                const Icon(Icons.arrow_forward_ios_rounded,
                    color: Colors.white, size: 18),
            ],
          ),
        ),
      );
    }
}
