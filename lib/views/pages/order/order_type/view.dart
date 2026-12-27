
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';

import '../../employers/select_employee/view.dart';

class OrderTypeView extends StatelessWidget {
  const OrderTypeView({super.key});

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);

  void openGeneralMessage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddOrderView(),
      ),
    );
  }

  void openPrivateMessage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SelectEmployeeForOrderView(),
      ),
    );
  }

  Widget buildOption({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.r),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: const Color(0xffE7D4B8)),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.07),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58.w,
              height: 58.w,
              decoration: BoxDecoration(
                color: gold.withOpacity(0.14),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(
                icon,
                color: primary,
                size: 30.sp,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.sp,
                      color: const Color(0xff806044),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: gold,
              size: 19.sp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F3F0),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: AppBack(
          pass: 'arrow-left.svg',
          onTap: () => Navigator.pop(context),
        ),
        title: Text(
          'إرسال تعليمات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 19.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 12.h),
            Text(
              'اختر نوع الرسالة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 19.sp,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'حدد إذا كانت التعليمات موجهة للجميع أو لموظف معين',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13.sp,
                color: const Color(0xff806044),
              ),
            ),
            SizedBox(height: 28.h),
            buildOption(
              context: context,
              title: 'رسالة عامة',
              description: 'إرسال التعليمات لكل الشركة أو لقسم أو وردية',
              icon: Icons.campaign_outlined,
              onTap: () => openGeneralMessage(context),
            ),
            SizedBox(height: 16.h),
            buildOption(
              context: context,
              title: 'رسالة خاصة',
              description: 'اختيار موظف معين وإرسال تعليمات له',
              icon: Icons.person_outline_rounded,
              onTap: () => openPrivateMessage(context),
            ),
          ],
        ),
      ),
    );
  }
}
