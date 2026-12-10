
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppProduct extends StatelessWidget {
  final String? productName;
  final String? productType;
  final num? productCount;
  final num? productSize;
  final num? productRows;

  const AppProduct({
    super.key,
    this.productName = '',
    this.productType = '',
    this.productCount = 0,
    this.productSize = 0,
    this.productRows = 0,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xff5A3A22);
    const gold = Color(0xffC49A55);
    const background = Color(0xffF5F3F0);

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: gold.withOpacity(0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow(
                    icon: Icons.inventory_2_outlined,
                    title: 'اسم الصنف',
                    value: productName ?? '',
                    primary: primary,
                  ),
                  SizedBox(height: 10.h),
                  _infoRow(
                    icon: Icons.category_outlined,
                    title: 'نوع الزجاج',
                    value: productType ?? '',
                    primary: primary,
                  ),
                  SizedBox(height: 10.h),
                  _infoRow(
                    icon: Icons.layers_outlined,
                    title: 'عدد الزجاجات',
                    value: '$productCount',
                    primary: primary,
                  ),
                  SizedBox(height: 10.h),
                  _infoRow(
                    icon: Icons.view_list_outlined,
                    title: 'عدد اللوط',
                    value: '$productRows',
                    primary: primary,
                  ),
                ],
              ),
            ),

            SizedBox(width: 10.w),

            Expanded(
              flex: 4,
              child: Container(
                constraints: BoxConstraints(minHeight: 145.h),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(
                    color: gold.withOpacity(0.45),
                  ),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: 5.w,
                  vertical: 10.h,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'الحجم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$productSize',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w900,
                          color: primary,
                        ),
                      ),
                    ),
                    Text(
                      'مل',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String value,
    required Color primary,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xffC49A55),
          size: 19.sp,
        ),
        SizedBox(width: 7.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value.isEmpty ? '-' : value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
