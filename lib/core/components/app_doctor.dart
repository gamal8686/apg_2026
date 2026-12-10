
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDoctor extends StatelessWidget {
  final IconData icon;
  final String text;
  final String subtitle;
  final String? subtitle2;
  final Color primary;
  final VoidCallback onTap;

  const AppDoctor({
    super.key,
    required this.icon,
    required this.text,
    required this.subtitle,
    required this.primary,
    required this.onTap,
    required this.subtitle2,
  });

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xffC49A55);

    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 13.w,
              vertical: 12.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: gold.withOpacity(0.35),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.06),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                children: [
                  Container(
                    width: 43.w,
                    height: 43.w,
                    decoration: BoxDecoration(
                      color: const Color(0xffF5F3F0),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: gold.withOpacity(0.4),
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: gold,
                      size: 23.sp,
                    ),
                  ),

                  SizedBox(width: 11.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: primary,
                          ),
                        ),

                        SizedBox(height: 3.h),

                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: primary.withOpacity(0.75),
                          ),
                        ),

                        if (subtitle2 != null &&
                            subtitle2!.isNotEmpty) ...[
                          SizedBox(height: 3.h),
                          Text(
                            subtitle2!,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xff39734A),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(width: 5.w),

                  Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: gold,
                    size: 17.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
