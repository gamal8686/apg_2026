
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_image.dart';

class AppEmployerIcon extends StatelessWidget {
  final String pass;
  final String title;
  final String subTitle;
  final String subTitle2;

  const AppEmployerIcon({
    super.key,
    required this.pass,
    required this.title,
    required this.subTitle,
    required this.subTitle2,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xffF4F4F6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 45.w,
            height: 45.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.07),
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: AppImage(
              path: pass,
              height: 25.h,
            ),
          ),

          SizedBox(width: 13.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w800,
                    color: const Color(0xff292D32),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subTitle2,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff999999),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          Flexible(
            child: Text(
              subTitle,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w900,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
