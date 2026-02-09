import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/shared/custom_text.dart';

class SpicySlider extends StatefulWidget {
  const SpicySlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.image,
  });
  final double value;
  final ValueChanged<double> onChanged;
  final String image;

  @override
  State<SpicySlider> createState() => _SpicySliderState();
}

class _SpicySliderState extends State<SpicySlider> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.network(widget.image, height: 200),

        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Gap(5),
            CustomText(text: 'Spicy'),
            Slider(
              min: 0,
              max: 1,
              value: widget.value,
              onChanged: widget.onChanged,
              activeColor: AppColors.primaryColor,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(text: '🥶'),
                Gap(100),
                CustomText(text: '🔥'),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
