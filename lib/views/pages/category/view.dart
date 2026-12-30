import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/auth/login/view.dart';
import 'package:company_apg_2026/views/pages/category/cubit.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/components/app_admin_card.dart';
import '../../../core/logic/shared_preferences.dart';
import '../employers/edite/view.dart';
import '../employers/employer_details/view.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  static const Color primaryColor = Color(0xff80634F);
  static const Color goldColor = Color(0xffC49A55);
  static const Color backgroundColor = Color(0xffFCFAF7);

  // الأقسام المسموح لها بإرسال التعليمات.
  static const Set<int> instructionSenderDepartmentIds = {
    14, // مهندسين
    15, // مدير وردية ب
    16, // مدير وردية أ
    17, // مدير وردية ج
    18, // مدير وردية د
    19, // رئيس قطاع الإنتاج
    20, // رئيس القطاع الإداري
    21, // رئيس قطاع المخازن
    22, // رئيس قطاع الأمن الإداري
    23, // رئيس قطاع الجراج
    24, // رئيس قطاع الأمن الصناعي
    25, // رئيس قطاع الصيانة
    26, // رئيس قطاع الجودة
  };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.watch<CategoryCubit>();
          final bool isFullAccess = cubit.isFullAccess;

          final departmentId = int.tryParse(
            cubit.userData?['department_id']?.toString() ?? '',
          );

          final bool canSendInstructions = instructionSenderDepartmentIds
              .contains(departmentId);

          final List<_DashboardItem> items = [
            if (isFullAccess)
              _DashboardItem(
                title: 'الإنتاج التام',
                subtitle: 'عرض الزجاجات والعبوات وأماكن تخزينها',
                path: 'box_admin.png',
                count: '${cubit.productCount}',
                pageIndex: 1,
              ),
            _DashboardItem(
              title: 'العاملين',
              subtitle: 'بيانات العاملين ومتابعة شؤونهم',
              path: 'under_ review.png',
              count: '${cubit.employeesCount}',
              pageIndex: 3,
            ),
            if (isFullAccess)
              _DashboardItem(
                title: 'سيارات التحميل',
                subtitle: 'متابعة سيارات التحميل والشحنات',
                path: 'car_car.png',
                count: '${cubit.carCount}',
                pageIndex: 2,
              ),
            _DashboardItem(
              title: 'التعليمات',
              subtitle: 'تعليمات الإدارة والتعليمات الخاصة بك',
              path: 'sheet.png',
              count: '${cubit.ordersCount}',
              pageIndex: 4,
            ),
            if (canSendInstructions)
              const _DashboardItem(
                title: 'إرسال تعليمات',
                subtitle: 'إرسال تعليمات عامة أو خاصة للعاملين',
                path: 'sheet.png',
                count: 'إرسال',
                pageIndex: 5,
              ),
          ];

          return Scaffold(
            backgroundColor: backgroundColor,
            body: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 15.h, 16.w, 25.h),
                children: [
                  // بيانات الموظف
                  Container(
                    padding: EdgeInsets.all(13.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22.r),
                      border: Border.all(color: const Color(0xffEEE8E2)),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            final userData = cubit.userData;

                            if (userData == null || userData['id'] == null) {
                              showMessage('بيانات الموظف غير متاحة حاليًا');
                              return;
                            }

                            goTo(EditeEmployerView(employeeId: userData['id']));
                          },
                          child: SizedBox(
                            width: 67.w,
                            height: 67.h,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipOval(
                                  child:
                                      cubit.userData?['image'] != null &&
                                          cubit.userData!['image']
                                              .toString()
                                              .isNotEmpty
                                      ? AppImage(
                                          path: cubit.userData!['image'],
                                          width: 67.w,
                                          height: 67.h,
                                        )
                                      : Container(
                                          color: const Color(0xffF3ECE6),
                                          child: Icon(
                                            Icons.person,
                                            size: 38.sp,
                                            color: primaryColor,
                                          ),
                                        ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 22.w,
                                    height: 22.h,
                                    decoration: BoxDecoration(
                                      color: goldColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.edit,
                                      size: 11.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cubit.userData?['name']?.toString() ??
                                    'موظف جديد',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xff292D32),
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                cubit.userData?['department_name']
                                            ?.toString()
                                            .isNotEmpty ==
                                        true
                                    ? cubit.userData!['department_name']
                                          .toString()
                                    : 'بدون وظيفة محددة',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xff8A817A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 5.w),
                        GestureDetector(
                          onTap: () async {
                            await Supabase.instance.client.auth.signOut();

                            await CashHelper.logeOut();

                            if (!context.mounted) return;

                            goTo(LoginView(), canPop: false);
                          },
                          child: AppBack(pass: 'logout.svg'),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 25.h),

                  // الترحيب
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 21.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22.r),
                      gradient: const LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [Color(0xff80634F), Color(0xffA68A73)],
                      ),
                    ),
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Row(
                          children: [

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مرحباً بك',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 23.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  'الشركة العربية للزجاج الدوائي',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 7.h),
                                Text(
                                  'إدارة ومتابعة أعمال الشركة بكفاءة',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 12.sp,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                                SizedBox(height: 12.h),
                              ],
                            ),
                            SizedBox(width: 25.w),
                            // أيقونة الملف الشخصي
                            Column(
                              children: [
                                Material(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () {
                                      final employeeData = cubit.userData;

                                      if (employeeData == null ||
                                          employeeData['id'] == null) {
                                        showMessage(
                                          'بيانات الموظف غير متاحة حاليًا',
                                        );
                                        return;
                                      }

                                      goTo(
                                          EmployerDetailsView(
                                            pass: employeeData['image'] ?? '',
                                            employeeId: employeeData['id'],
                                          )
                                      );
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.all(12.r),
                                      child: Icon(
                                        Icons.account_circle_outlined,
                                        color: Colors.white,
                                        size: 32.sp,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  '  الملف الشخصي',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],

                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 25.h),

                  // عنوان الخدمات
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 25.h,
                        decoration: BoxDecoration(
                          color: goldColor,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                      ),
                      SizedBox(width: 9.w),
                      Text(
                        'الخدمات والأقسام',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xff44372F),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${items.length} خدمات',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xff9A8D82),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 15.h),

                  // شبكة الكروت
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 14.h,
                      mainAxisExtent: 225.h,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return GestureDetector(
                        onTap: () {
                          goTo(HomePage(initialIndex: item.pageIndex));
                        },
                        child: AppParsonCard(
                          title: item.title,
                          subtitle: item.subtitle,
                          path: item.path,
                          count: item.count,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DashboardItem {
  final String title;
  final String subtitle;
  final String path;
  final String count;
  final int pageIndex;

  const _DashboardItem({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.count,
    required this.pageIndex,
  });
}
