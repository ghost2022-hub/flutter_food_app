import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/shared/custom_text.dart';

class CustomBtn extends StatelessWidget {
  const CustomBtn({
    super.key,
    required this.text,
    this.onTap,
    this.width,
    this.color,
    this.widget,
    this.gap,
  });
  final String text;
  final Function()? onTap;
  final double? width;
  final Color? color;
  final Widget? widget;
  final double? gap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,

      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.primaryColor,
        minimumSize: Size(width ?? 100, 50),
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Row(
        children: [
          CustomText(
            text: text,
            color: Colors.white,
            size: 20,
            weight: FontWeight.bold,
          ),
          Gap(gap ?? 0.0),
          widget ?? SizedBox.shrink(),
        ],
      ),
    );
  }
}
