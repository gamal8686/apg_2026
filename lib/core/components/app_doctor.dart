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
    required this.onTap, required this.subtitle2,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(13.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: const Color(0xffE9E1D8),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: EdgeInsets.all(9.r),
                    decoration: BoxDecoration(
                      color: const Color(0xffF3ECE4),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      icon,
                      color: primary,
                      size: 25.sp,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w800,
                      fontSize: 18.sp,
                      color: primary,
                    ),
                  ),
                ],),


                SizedBox(height: 4.h),

                Center(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w800,
                      fontSize: 12.sp,
                      color: primary,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                Center(
                  child: RichText(
                    textDirection: TextDirection.ltr,
                    text: TextSpan(
                      children: [

                        TextSpan(
                          text: subtitle2?.replaceFirst('\$', '') ?? '0',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w900,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  )
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}