import 'package:company_apg_2026/core/components/app_doctor.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/doctor/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';
import '../car/car/view.dart';
import '../employers/employer/view.dart';
import 'cubit.dart';

class DoctorView extends StatefulWidget {
  const DoctorView({super.key});

  @override
  State<DoctorView> createState() => _DoctorViewState();
}

class _DoctorViewState extends State<DoctorView> {
  final Color primary = const Color(0xff5A3A22);
  final Color gold = const Color(0xffC49A55);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorCubit()
        ..getDoctorData(),

      child: Builder(
        builder: (context) {
          final cubit = context.read<DoctorCubit>();
          return Scaffold(
            backgroundColor: const Color(0xffF5F3F0),
            body: SingleChildScrollView(
              child: Column(
                children: [

                  BlocBuilder<DoctorCubit, DoctorState>(
                    builder: (context, state) {
                      final cubit = context.read<DoctorCubit>();
                      print('IMAGE URL = ${cubit.doctorImage}');
                      if (state is DoctorLoadingState) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      return Container(
                        width: double.infinity,
                        padding: EdgeInsets.only(
                          top: 40.h,
                          bottom: 20.h,
                          right: 20.w,
                          left: 20.w,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primary, const Color(0xff806044)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(35.r),
                            bottomRight: Radius.circular(35.r),
                          ),
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                onPressed: () => SystemNavigator.pop(),
                                icon: Icon(
                                  Icons.business_rounded,
                                  size: 30.sp,
                                  color: gold,
                                ),
                              ),
                            ),

                            SizedBox(height: 25.h),

                            // Doctor Image From Supabase
                            Container(
                              padding: EdgeInsets.all(4.r),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: gold, width: 3.w),
                              ),
                              child: ClipOval(
                                child: cubit.doctorImage.isNotEmpty
                                    ? Image.network(
                                  cubit.doctorImage,
                                  height: 100.h,
                                  width: 100.w,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.person,
                                      size: 100.sp,
                                      color: Colors.white,
                                    );
                                  },
                                )
                                    : Icon(
                                  Icons.person,
                                  size: 100.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            SizedBox(height: 12.h),

                            // Doctor Name From Supabase
                            Text(
                              'دكتور / ${cubit.doctorName}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            SizedBox(height: 5.h),

                            // Job Title From Supabase
                            Text(
                              cubit.doctorJobTitle,
                              style: TextStyle(
                                color: const Color(0xffE7D4B8),
                                fontSize: 14.sp,
                                fontFamily: 'Cairo',
                              ),
                            ),

                            SizedBox(height: 15.h),

                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: const Text(
                                'الشركة العربية للزجاج الدوائي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),


                  SizedBox(height: 25.h),

                  // Departments title
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    child: Row(
                      children: [
                        Container(
                          width: 4.w,
                          height: 25.h,
                          decoration: BoxDecoration(
                            color: gold,
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                        SizedBox(width: 9.w),
                        Text(
                          'إدارة أقسام الشركة',
                          style: TextStyle(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 5.h),


                  BlocBuilder<DoctorCubit, DoctorState>(
                    builder: (context, state) {
                      final cubit = context.read<DoctorCubit>();

                      if (state is DoctorLoadingState) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is DoctorErrorState) {
                        return Center(
                          child: Text(
                            'حدث خطأ: ${state.message}',
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }

                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: cubit.departments.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                                childAspectRatio: 1.2,
                              ),
                          itemBuilder: (context, index) {
                            final item = cubit.departments[index];

                            return AppDoctor(
                              icon: item['icon'],
                              text: item['title'],
                              subtitle: item['subtitle'],
                              subtitle2: item['subtitle_2']?.toString() ?? '',
                              primary: primary,
                              onTap: () => cubit.openDepartment(item['title']),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 25.h),

                  // Salary details
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: ExpansionTileCard(
                      baseColor: Colors.white,
                      expandedColor: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      leading: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: gold,
                      ),
                      title: Text(
                        'تفاصيل الراتب',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          color: primary,
                          fontSize: 16.sp,
                        ),
                      ),
                      children: [
                        const Divider(),
                        ...cubit.salaryDetails.map(
                          (item) => _salaryRow(item['title']!, item['value']!),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _salaryRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              color: primary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}
