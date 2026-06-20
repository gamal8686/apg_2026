import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/components/app_image.dart';

class AppPenalties extends StatelessWidget {
  final List<Map<String, dynamic>> penalties;
  final GlobalKey<State<StatefulWidget>> tileKey;
  const AppPenalties({super.key, required this.penalties, required this.tileKey});

  @override
  Widget build(BuildContext context) {
    return  ExpansionTileCard(
      onExpansionChanged: (isExpanded) {
        if (isExpanded) {
          Future.delayed(Duration(milliseconds: 300), () {
            Scrollable.ensureVisible(
            tileKey.currentContext!,
              duration: Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          });
        }
      },
      baseColor: Colors.grey[200],

      expandedColor: Colors.white,
      title: Text(
        'سجل الغيايات والجزاءات',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              penalties.isNotEmpty
                  ? Column(
                children: penalties.map((p) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          p['reason']?.toString() ?? 'بدون سبب',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16.sp,
                            fontFamily: 'Cairo',
                          ),
                        ),

                        SizedBox(height: 8.h),


                        Row(
                          children: [
                            AppImage(path: 'data_time.png', height: 18.h),
                            SizedBox(width: 8.w),
                            Text(
                              p['penalty_date'] != null
                                  ? p['penalty_date'].toString().substring(0, 10)
                                  : 'بدون تاريخ',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 6.h),


                        if (p['Side'] != null)
                          Row(
                            children: [
                              AppImage(path: 'i_image.png', height: 18.h),
                              SizedBox(width: 8.w),
                              Text(
                                p['Side'].toString()??'بدون جهة',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                }).toList(),
              )
                  : Text(
                'لا يوجد غيابات',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
