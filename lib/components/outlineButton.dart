import 'package:flutter/material.dart';

class OutLineButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const OutLineButton({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: Colors.white.withValues(alpha: 0.15),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(title == '이전' ? Icons.arrow_back_ios_rounded : null, color: Colors.white, size: 18,),
              if (title == '이전')
                SizedBox(width: 10,),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: "NotoSansKR",
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (title == '잘 모르겠어요')
                SizedBox(width: 10,),
              Icon(title == '잘 모르겠어요' ? Icons.arrow_forward_ios_rounded : null, color: Colors.white, size: 18,),

            ],
          ),
        ),
      );
  }
}
