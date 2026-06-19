import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/admin.dart';
import 'package:company_apg_2026/views/pages/employer/holidays/holiday/view.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/components/app_container_par.dart';
import '../../../../core/components/app_divider.dart';
import '../../../../core/components/app_employer_icon.dart';
import '../../../../core/components/app_light_dark.dart';
import '../../../../core/logic/helper_methods.dart';

import '../../home_page/view.dart';
import '../edite/view.dart';
import 'cubit.dart';

class EmployerDetailsView extends StatefulWidget {
  final String? pass;
  final int employeeId;

  const EmployerDetailsView({
    super.key,
    this.pass,
    required this.employeeId,
  });

  @override
  State<EmployerDetailsView> createState() => _EmployerDetailsViewState();
}

class _EmployerDetailsViewState extends State<EmployerDetailsView> {
  Map<String, dynamic>? employeeData;
  List<Map<String, dynamic>> penalties = [];
  Future<void> getEmployeeData() async {
    final resp = await Supabase.instance.client
        .from('employees')
        .select()
        .eq('id', widget.employeeId)
        .single();

setState(() {
  employeeData = resp;
});

  }
  //todo
  Future<void> getPenalties() async {
    final penaltiesResp = await Supabase.instance.client
        .from('penalties')
        .select()
        .eq('employee_id', widget.employeeId);
    print(widget.employeeId);
    print(penaltiesResp);

    setState(() {
      penalties = List<Map<String, dynamic>>.from(penaltiesResp );
    });


  }

  @override
  void initState() {
    super.initState();
    getEmployeeData();
    getPenalties();
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmployerDetailsCubit(),
      child: Builder(
        builder: (context) {
          final cubit = BlocProvider.of<EmployerDetailsCubit>(context);
          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: AppBack(
                  pass: 'arrow-left.svg',
                  onTap: () {
                    goTo(HomePage(initialIndex: 3));
                  },
                ),
              ),
              title: Text(
                'العاملين',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),
              actions: [AppLightDark()],
            ),
            body: ListView(
              padding: EdgeInsets.all(15),
              children: [
                AppContainerPar(),
                SizedBox(height: 20.h),
                Center(
                  child: ClipOval(
                    child: AppImage(path: widget.pass ?? 'edite_image.png', height: 100.h),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5.w,
                  children: [
                    AppImage(path: 'profile.svg', height: 20.h),
                    SizedBox(width: 10.w),
                    Text(
                        employeeData?['name'] ?? '...loading',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                        fontFamily: 'Cairo',
                        color: Color(0xff292D32),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5.w,
                  children: [
                    AppImage(path: 'phone.png', height: 20.h),
                    SizedBox(width: 10.w),
                    Text(
                      employeeData?['phone'] ?? '...loading',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                        fontFamily: 'Cairo',
                        color: Color(0xff292D32),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                AppDivider(),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Expanded(
                      child: AppEmployerIcon(
                        pass: 'data_employer.png',
                        title: 'الاجازات',
                        subTitle: employeeData?['holiday']?.toString() ?? '...loading',
                        subTitle2: 'في الصندوق ${employeeData?['box']?.toString() ?? '0'} يوم',
                      ),
                    ),
                    Expanded(
                      child: AppEmployerIcon(
                        pass: 'x_employer.png',
                        title: 'الغيابات',
                        subTitle: employeeData?['penalties_count']?.toString() ?? '...loading',
                        subTitle2: ' هذا الشهر',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                Row(
                  children: [
                    Expanded(
                      child: AppEmployerIcon(
                        pass: 'wallet_employer.png',
                        title: 'الراتب',
                        subTitle: employeeData?['salary']?.toString() ?? '...loading',
                        subTitle2: ' الصافي',
                      ),
                    ),
                    Expanded(
                      child: AppEmployerIcon(
                        pass: 'boll_employer.png',
                        title: 'التعليمات',
                        subTitle: '5 تعليمات',
                        subTitle2: ' نشطه ',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                ExpansionTileCard(
                  key: cubit.tileKey,
                  onExpansionChanged: (isExpanded) {
                    if (isExpanded) {
                      Future.delayed(Duration(milliseconds: 300), () {
                        Scrollable.ensureVisible(
                          cubit.tileKey.currentContext!,
                          duration: Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      });
                    }
                  },
                  baseColor: Colors.grey[200],

                  expandedColor: Colors.white,
                  title: Text(
                    'سجل الاجازات',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppButton(
                            text: 'الاجازات',
                            onPressed: () {
                              goTo(HolidayDetailsView(employeeId:widget.employeeId ,));
                            },
                            width: double.infinity,
                          ),

                          SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                ExpansionTileCard(
                  onExpansionChanged: (isExpanded) {
                    if (isExpanded) {
                      Future.delayed(Duration(milliseconds: 300), () {
                        Scrollable.ensureVisible(
                          cubit.tileKey.currentContext!,
                          duration: Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      });
                    }
                  },
                  baseColor: Colors.grey[200],

                  expandedColor: Colors.white,
                  title: Text(
                    'سجل الغيابات',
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
                ),
                SizedBox(height: 5.h),
                ExpansionTileCard(
                  onExpansionChanged: (isExpanded) {
                    if (isExpanded) {
                      Future.delayed(Duration(milliseconds: 300), () {
                        Scrollable.ensureVisible(
                          cubit.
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
                                '8500 جنيه',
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
                            '+ 500 جنيه بدل انتقال',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              color: Colors.green,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            '+ 500 جنيه حافز اداء',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              color: Colors.green,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            '-800 جنيه تامينات',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              color: Colors.red,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            '-300 جنيه ضرائب',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              color: Colors.red,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            '-200 جنيه خصم غيابات',
                            style: TextStyle(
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
                ),
                SizedBox(height: 5.h),
                ExpansionTileCard(
                  onExpansionChanged: (isExpanded) {
                    if (isExpanded) {
                      Future.delayed(Duration(milliseconds: 300), () {
                        Scrollable.ensureVisible(
                          cubit.tileKey.currentContext!,
                          duration: Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      });
                    }
                  },
                  baseColor: Colors.grey[200],

                  expandedColor: Colors.white,
                  title: Text(
                    'التعليمات النشطه',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15.r),
                        border: Border.all(color: Color(0xffC6B0A3)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 10.h),

                            Container(
                              height: 40.h,
                              width: 90.w,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(25.r),
                              ),
                              child: Center(
                                child: Text(
                                  'عاجل',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Cairo',
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'تعليمات جديده بخصوص اضافه الموظفين',

                              style: TextStyle(
                                color: Theme.of(context).primaryColor,

                                fontFamily: 'Cairo',
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              '  الهاتف والبريد الالكتروني تم تحديث طريقه ادخال البيانات ويجب التاكد من رقم',

                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontFamily: 'Cairo',
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                AppImage(
                                  color: Theme.of(context).primaryColor,
                                  path: 'time.png',
                                  height: 15.h,
                                  width: 15.w,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  'منذ 5 دقائق',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                SizedBox(width: 10.w),
                              ],
                            ),
                            SizedBox(height: 10.h),

                            SizedBox(height: 10.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                //todo
                // if(Admin.isAdmin)
                AppButton(
                  text: 'تعديل بيانات الموظف',
                  onPressed: () {
                   // goTo(EditeEmployerView(employeeId: userData!['id'],));
                  },
                  width: 122.w,
                ),
                SizedBox(height: 5.h),
                //todo
                //if(Admin.isAdmin)
                AppButton(
                  text: 'حذف الموظف',
                  onPressed: () {},
                  width: 122.w,
                  color: Color(0xffC92A2A),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}
