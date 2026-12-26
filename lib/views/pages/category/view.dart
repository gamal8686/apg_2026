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
import '../employers/edite/view.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.watch<CategoryCubit>();
          return Scaffold(
            body: SafeArea(
              child: ListView(
                padding: EdgeInsets.all(15.h),

                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: GestureDetector(
                          onTap: () {
                            final userData = cubit.userData;

                            if (userData == null || userData['id'] == null) {
                              showMessage('بيانات الموظف غير متاحة حاليًا');
                              return;
                            }

                            goTo(
                              EditeEmployerView(
                                employeeId: userData['id'],
                              ),
                            );
                          },
                          child: SizedBox(
                            width: 70.w,
                            height: 70.h,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (cubit.userData?['image'] != null &&
                                    cubit.userData!['image'].toString().isNotEmpty)
                                  AppImage(
                                    path: cubit.userData!['image'],
                                    height: 70.h,
                                    width: 70.w,
                                  )
                                else
                                  Container(
                                    color: Colors.white,
                                    child: Icon(
                                      Icons.person,
                                      size: 42.sp,
                                      color: Colors.grey,
                                    ),
                                  ),

                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 23.w,
                                    height: 23.h,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: 15.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Column(
                        children: [
                          Text(
                            cubit.userData?['name'] ?? 'موظف جديد',
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 20.sp,
                              fontFamily: 'Cairo',
                              color: Color(0xff292D32),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.clip,
                          ),
                          SizedBox(width: 15.h),

                          Text(
                            cubit.userData?['job_title'] ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              color: Color(0xff292D32),
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      AppBack(
                        pass: 'logout.svg',
                        onTap: () async {
                          await Supabase.instance.client.auth.signOut();

                          goTo(LoginView(), canPop: false);
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),
                  Text(
                    'اهلا بكم في الشركة العربية للزجاج الدوائى',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                      fontFamily: 'Cairo',
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Text(
                    'اداره الانتاج والمخزون بكفاءه',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18.sp,
                      fontFamily: 'Cairo',
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.70),
                    ),
                  ),
                  SizedBox(height: 15.h),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            goTo(HomePage(initialIndex: 1));
                          },
                          child: AppParsonCard(
                            title: 'الانتاج التام',
                            subtitle: '     عرض كل الزجاجات \n     والعبوات واماكنها',
                            path: 'box_admin.png',
                            count:'${cubit.productCount} ',
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            goTo(HomePage(initialIndex: 3));
                          },
                          child: AppParsonCard(
                            title: 'العاملين',
                            subtitle: 'تحديث عدد العاملين:\n      لهذا اليوم',
                            path: 'under_ review.png',
                            count: ' ${cubit.employeesCount}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            goTo(HomePage(initialIndex: 2));
                          },
                          child: AppParsonCard(
                            title: 'سيارات التحميل',
                            subtitle: 'مواعيد الشحنات \nالقادمه وتفاصيلها',
                            path: 'car_car.png',
                            count: '${cubit.carCount}',
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            goTo(HomePage(initialIndex: 4));
                          },
                          child: AppParsonCard(
                            title: 'التعليمات',
                            subtitle: 'اطلع علي تعليماتك\n او تعليمات المدير',
                            path: 'sheet.png',
                            count: '${cubit.ordersCount}',
                          ),
                        ),
                      ),
                    ],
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
