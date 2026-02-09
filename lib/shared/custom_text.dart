import 'package:flutter/material.dart';

class CustomText extends StatelessWidget {
  const CustomText({
    super.key,
    required this.text,
    this.color,
    this.weight,
    this.size,
  });

  final String text;
  final Color? color;
  final FontWeight? weight;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textScaler: TextScaler.linear(.9),
      maxLines: 2,
      overflow: TextOverflow.clip,
      style: TextStyle(fontSize: size, color: color, fontWeight: weight),
    );
  }
}
