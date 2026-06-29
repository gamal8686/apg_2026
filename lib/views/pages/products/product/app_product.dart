import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppProduct extends StatelessWidget {
  final String? productName;
  final String? productType;
  final num? productCount;
  final num? productSize;

  const AppProduct({
    super.key,
    this.productName = '',
    this.productType = '',
    this.productCount = 0,
    this.productSize = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15.r),
              color: Theme.of(context).primaryColor,
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 10, bottom: 10, top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(width: 10.w),
                            AppImage(
                              path: 'bottel_product.png',
                              height: 25.h,
                              width: 25.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                productName!,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Cairo',
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(width: 10.w),
                            AppImage(
                              path: 'bottel_product.png',
                              height: 25.h,
                              width: 25.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                productType!,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Cairo',
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(width: 10.w),
                            AppImage(path: 'array.png', height: 20.h, width: 20.w),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                               '$productCount',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Cairo',
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 100.h,
                    child: VerticalDivider(
                      thickness: 1.5,
                      width: 20.w,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(
                    width: 200.w,
                    child: Center(
                      child: Text(
                      '$productSize',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 50.sp,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Cairo',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
