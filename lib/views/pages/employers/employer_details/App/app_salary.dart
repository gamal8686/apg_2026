import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSalary extends StatelessWidget {
  final GlobalKey<State<StatefulWidget>> salaryKey;
  final List<Map<String, dynamic>> salary;

  const AppSalary({super.key, required this.salaryKey,  required this.salary});

  @override
  Widget build(BuildContext context) {
    return ExpansionTileCard(
      key: salaryKey,
      onExpansionChanged: (isExpanded) {
        if (isExpanded) {
          Future.delayed(const Duration(milliseconds: 300), () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final ctx = salaryKey.currentContext;
              if (ctx != null) {
                Scrollable.ensureVisible(
                  ctx,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              }
            });
          });
        }
      },
      baseColor: Colors.grey[200],

      expandedColor: Colors.white,
      title: Text(
        'تفاصيل الراتب',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),
              Row(
                children: [
                  Text(
                    'الراتب الاساسي : ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15.sp,
                      fontFamily: 'Cairo',
                      color: Color(0xff292D32),
                    ),
                  ),
                  Text(
                    '${salary.isNotEmpty ? salary[0]['basic_salary'] ?? 'لا يوجد مبلغ ' : 0} جنيه',


                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 18.sp,
                      fontFamily: 'Cairo',
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                '${salary.isNotEmpty ? salary[0]['transport'] ?? 0 : 0} جنيه بدل انتقال +',

                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                '${salary.isNotEmpty ? salary[0]['bonus'] ?? 0 : 0} جنيه حافز +',

                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: Colors.green,
                ),
              ),
              SizedBox(height: 10.h),
              Text(

                '${salary.isNotEmpty ? salary[0]['insurance'] ?? 0 : 0} جنيه تامينات -',                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: Colors.red,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                '${salary.isNotEmpty ? salary[0]['taxes'] ?? 0 : 0} جنيه ضرائب -',                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: Colors.red,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                '${salary.isNotEmpty ? salary[0]['absence'] ?? 0 : 0} جنيه غياب -',                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                  color: Colors.red,
                ),
              ),
              SizedBox(height: 5.h),
            ],
          ),
        ),
      ],
    ) ;
  }
}
