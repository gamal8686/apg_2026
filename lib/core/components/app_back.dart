import 'package:flutter/material.dart';
import 'app_image.dart';

class AppBack extends StatelessWidget {
  final String pass;
  final double? radius;
  final Function()? onTap;
  final double? heightImage;

  const AppBack({
    super.key,
    required this.pass,
    this.radius,
    this.onTap,
    this.heightImage = 20,
  });

  @override
  Widget build(BuildContext context) {
    final double circleSize = (radius ?? 20) * 2;

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: circleSize,
          height: circleSize,
          child: CircleAvatar(
            backgroundColor:
            Theme.of(context).primaryColor.withValues(alpha: 0.15),
            radius: radius,
            child: AppImage(
              path: pass,
              height: heightImage,
            ),
          ),
        ),
      ),
    );
  }
}