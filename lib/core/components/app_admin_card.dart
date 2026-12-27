
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_back.dart';

class AppParsonCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String path;
  final String count;

  const AppParsonCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.path,
    required this.count,
  });

  static const Color primaryColor = Color(0xff80634F);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220.h,
      width: double.infinity,
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: const Color(0xffEAE2DA),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.09),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 75.w,
            height: 75.h,
            decoration: BoxDecoration(
              color: const Color(0xffF7F1EC),
              borderRadius: BorderRadius.circular(21.r),
            ),
            alignment: Alignment.center,
            child: AppBack(
              pass: path,
              radius: 45,
              heightImage: 55,
            ),
          ),

          Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xff44372F),
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                subtitle.trim(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.sp,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xff8A817A),
                ),
              ),
            ],
          ),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 7.h),
            decoration: BoxDecoration(
              color: const Color(0xffF5EEE8),
              borderRadius: BorderRadius.circular(13.r),
            ),
            child: Text(
              count.trim(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 20.sp,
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
