
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppProduct extends StatelessWidget {
  final String? productName;
  final String? productType;

  // القيم الرقمية تفضل أرقام
  final num? productCount;
  final String? productSize;
  final num? productRows;

  const AppProduct({
    super.key,
    this.productName,
    this.productType,
    this.productCount,
    this.productSize,
    this.productRows,
  });

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);

  String _formatNumber(num? value) {
    if (value == null) return '0';

    if (value % 1 == 0) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AutoSizeText(
                    productName?.trim().isNotEmpty == true
                        ? productName!
                        : 'بدون اسم',
                    maxLines: 2,
                    minFontSize: 13,
                    maxFontSize: 18,
                    stepGranularity: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: primary,
                      height: 1.3,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  constraints: BoxConstraints(maxWidth: 105.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 11.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(9.r),
                    border: Border.all(
                      color: gold.withOpacity(0.5),
                    ),
                  ),
                  child: AutoSizeText(
                    '${productSize?.trim().isNotEmpty == true ? productSize!.trim() : '-'}',
                    maxLines: 1,
                    minFontSize: 11,
                    maxFontSize: 17,
                    stepGranularity: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10.h),

            Divider(
              height: 1,
              thickness: 0.8,
              color: gold.withOpacity(0.25),
            ),

            SizedBox(height: 10.h),

            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              spacing: 12.w,
              runSpacing: 9.h,
              children: [
                _detail(
                  icon: Icons.category_outlined,
                  label: 'النوع',
                  value: productType ?? '-',
                ),
                _detail(
                  icon: Icons.water_drop_outlined,
                  label: 'الزجاجات',
                  value: _formatNumber(productCount),
                ),
                _detail(
                  icon: Icons.inventory_2_outlined,
                  label: 'البالتات',
                  value: _formatNumber(productRows),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16.sp,
          color: gold,
        ),
        SizedBox(width: 4.w),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade600,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 100.w),
              child: AutoSizeText(
                value,
                maxLines: 1,
                minFontSize: 10,
                maxFontSize: 14,
                stepGranularity: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
