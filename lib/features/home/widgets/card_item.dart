import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/shared/custom_text.dart';

class CardItem extends StatelessWidget {
  const CardItem({
    super.key,
    required this.image,
    required this.text,
    required this.desc,
    required this.rate,
  });
  final String image, text, desc, rate;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentGeometry.topCenter,
          end: AlignmentGeometry.bottomCenter,
          colors: [
            Colors.grey.shade200,
            Colors.grey.shade300,
            Colors.grey.shade400,
          ],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    bottom: -7,
                    right: 0,
                    left: 0,

                    child: Image.asset('assets/icon/shadow.png'),
                  ),
                  Image.network(image, width: 120, height: 120),
                ],
              ),
            ),

            Gap(20),
            CustomText(text: text, weight: FontWeight.bold),
            CustomText(text: desc),
            Spacer(),
            Row(
              children: [
                Icon(CupertinoIcons.star_fill, color: Colors.amber, size: 16),

                CustomText(text: rate),
                Spacer(),
                Icon(
                  CupertinoIcons.heart,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
