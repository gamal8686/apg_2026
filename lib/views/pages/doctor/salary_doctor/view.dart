
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:company_apg_2026/core/components/app_search.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';

import '../../../../core/components/app_image.dart';
import '../../../../core/logic/helper_methods.dart';
import '../../employers/employer_details/view.dart';
import 'cubit.dart';
import 'state.dart';

class SalaryDoctorView extends StatelessWidget {
  const SalaryDoctorView({
    super.key,
    this.isSelectingEmployee = false,
  });

  final bool isSelectingEmployee;

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SalaryCubit(),
      child: Scaffold(
        backgroundColor: const Color(0xffF5F3F0),
        appBar: AppBar(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          centerTitle: true,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            color: Colors.white,
          ),
          title: Text(
            isSelectingEmployee ? 'اختيار الموظف' : 'مرتبات الموظفين',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 19.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: BlocBuilder<SalaryCubit, SalaryDoctorState>(
          builder: (context, state) {
            final cubit = context.read<SalaryCubit>();

            if (state is SalaryDoctorLoadingState) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SalaryDoctorErrorState) {
              return Center(child: Text(state.message));
            }

            return Padding(
              padding: EdgeInsets.all(15.w),
              child: Column(
                children: [
                  AppSearch(
                    labelText: 'ابحث بالرقم الوظيفي',
                    onChanged: cubit.searchEmployee,
                  ),
                  SizedBox(height: 15.h),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'عدد الموظفين: ${cubit.filteredEmployees.length}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: cubit.filteredEmployees.length,
                      itemBuilder: (context, index) {
                        final employee = cubit.filteredEmployees[index];

                        final salary =
                        (employee['total_salary'] as num).toStringAsFixed(0);

                        return InkWell(
                          borderRadius: BorderRadius.circular(16.r),
                          onTap: () {
                            if (isSelectingEmployee) {
                              goTo(
                                AddOrderView(
                                  employeeId: employee['id'],
                                  employeeName: employee['name'],
                                ),
                              );
                            } else {
                              goTo(
                                EmployerDetailsView(
                                  employeeId: employee['id'],
                                ),
                              );
                            }
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.all(15.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: const Color(0xffE7D4B8),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withOpacity(0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: AppImage(
                                    path: employee['image'] ?? '',
                                    height: 75.h,
                                    width: 75.w,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        employee['name'],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        'الرقم الوظيفي: ${employee['employee_number']}',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 13.sp,
                                          color: const Color(0xff806044),
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      InkWell(
                                        onTap: () async {
                                          final phone = employee['phone']?.toString().trim() ?? '';

                                          if (phone.isEmpty) {
                                            showMessage('رقم الهاتف غير متوفر');
                                            return;
                                          }

                                          final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');

                                          final uri = Uri(
                                            scheme: 'tel',
                                            path: cleanPhone,
                                          );

                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(
                                              uri,
                                              mode: LaunchMode.externalApplication,
                                            );
                                          } else {
                                            showMessage('تعذر فتح تطبيق الاتصال');
                                          }
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [

                                            InkWell(
                                              onTap: () async {
                                                final phone = employee['phone']?.toString().trim() ?? '';

                                                if (phone.isEmpty) {
                                                  showMessage('رقم الهاتف غير متوفر');
                                                  return;
                                                }

                                                final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
                                                final uri = Uri(scheme: 'tel', path: cleanPhone);

                                                if (await canLaunchUrl(uri)) {
                                                  await launchUrl(
                                                    uri,
                                                    mode: LaunchMode.externalApplication,
                                                  );
                                                } else {
                                                  showMessage('تعذر فتح تطبيق الاتصال');
                                                }
                                              },
                                              borderRadius: BorderRadius.circular(8.r),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(vertical: 3.h),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.call_rounded,
                                                      color: const Color(0xff39734A),
                                                      size: 23.sp,
                                                    ),
                                                    SizedBox(width: 8.w),
                                                    Text(
                                                      employee['phone']?.toString() ?? 'غير متوفر',
                                                      style: TextStyle(
                                                        fontFamily: 'Cairo',
                                                        fontSize: 15.sp,
                                                        fontWeight: FontWeight.bold,
                                                        color: const Color(0xff39734A),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                if (isSelectingEmployee)
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: gold,
                                    size: 20.sp,
                                  )
                                else
                                  Column(
                                    children: [
                                      Icon(
                                        Icons.account_balance_wallet_rounded,
                                        color: gold,
                                        size: 23.sp,
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        '\$$salary',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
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
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
