
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/admin.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/employers/employer/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/components/app_container_par.dart';
import '../../../../core/components/app_search.dart';
import '../../../../core/logic/shared_preferences.dart';
import '../employer_details/view.dart';
import 'cubit.dart';
import 'model.dart';

class EmployerView extends StatefulWidget {
  const EmployerView({
    super.key,
    this.fromDoctor = false,
  });

  final bool fromDoctor;

  @override
  State<EmployerView> createState() => _EmployerViewState();
}

class _EmployerViewState extends State<EmployerView> {
  void _openEmployeeDetails(EmployeeModel employee) {
    final currentUserId = CashHelper.userId;

    if (widget.fromDoctor ||
        Admin.isAdmin ||
        employee.userId == currentUserId) {
      goTo(
        EmployerDetailsView(
          pass: employee.image,
          employeeId: employee.id,
        ),
      );
    } else {
      showMessage('غير مسموح لك بعرض بيانات موظف آخر');
    }
  }

  Future<void> _callEmployee(String phone) async {
    final cleanPhone = phone.trim();

    if (cleanPhone.isEmpty) {
      showMessage('لا يوجد رقم هاتف لهذا العامل');
      return;
    }

    final uri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        showMessage('تعذر فتح تطبيق الاتصال');
      }
    } catch (e) {
      if (mounted) {
        showMessage('تعذر فتح تطبيق الاتصال');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmployerCubit(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: !widget.fromDoctor,
              leading: widget.fromDoctor
                  ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                ),
                color: Colors.black87,
              )
                  : null,
              centerTitle: true,
              backgroundColor: Colors.transparent,
              title: Text(
                'العاملين',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            body: BlocBuilder<EmployerCubit, EmployerState>(
              builder: (context, state) {
                final cubit = context.read<EmployerCubit>();

                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppContainerPar(),

                      SizedBox(height: 10.h),

                      AppSearch(
                        labelText: ' ابحث بالرقم الوظيفي',
                        onChanged: (value) {
                          cubit.searchEmployee(value);
                        },
                      ),

                      SizedBox(height: 10.h),

                      SizedBox(
                        height: 55.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: cubit.departments.length,
                          itemBuilder: (context, index) {
                            final isSelected =
                                index == cubit.selectedIndex;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  cubit.changeDepartment(index);
                                },
                                child: AnimatedScale(
                                  duration:
                                  const Duration(milliseconds: 250),
                                  curve: Curves.easeInOut,
                                  scale: isSelected ? 1.15 : 0.95,
                                  child: AnimatedContainer(
                                    duration:
                                    const Duration(milliseconds: 250),
                                    curve: Curves.easeInOut,
                                    width: isSelected ? 105.w : 90.w,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context).primaryColor
                                          : Colors.white,
                                      borderRadius:
                                      BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: isSelected
                                              ? Theme.of(context)
                                              .primaryColor
                                              .withOpacity(0.3)
                                              : Colors.black12,
                                          blurRadius:
                                          isSelected ? 12 : 5,
                                          offset: Offset(
                                            0,
                                            isSelected ? 5 : 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        curve: Curves.easeInOutQuint,
                                        style: TextStyle(
                                          fontSize: isSelected
                                              ? 16.sp
                                              : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Cairo',
                                          color: isSelected
                                              ? Colors.white
                                              : Theme.of(context)
                                              .primaryColor,
                                        ),
                                        child: Text(
                                          cubit.departments[index].name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 20.h),

                      Text(
                        'اجمالي الموظفين : ${cubit.filteredEmployees.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          fontFamily: 'Cairo',
                          color: const Color(0xff292D32),
                        ),
                      ),

                      SizedBox(height: 10.h),

                      Expanded(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: cubit.filteredEmployees.length,
                          itemBuilder: (context, index) {
                            final employee =
                            cubit.filteredEmployees[index];

                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: 12.h,
                                left: 4.w,
                                right: 4.w,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  _openEmployeeDetails(employee);
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12.r),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                    BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: const Color(0xffEEEEEE),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(0.055),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // صورة العامل
                                      Container(
                                        padding: EdgeInsets.all(3.r),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Theme.of(context)
                                                .primaryColor
                                                .withOpacity(0.25),
                                            width: 2,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: SizedBox(
                                            width: 78.w,
                                            height: 78.h,
                                            child: employee.image.isNotEmpty
                                                ? AppImage(
                                              path: employee.image,
                                              height: 78.h,
                                            )
                                                : Container(
                                              color: const Color(
                                                0xffF5F3F0,
                                              ),
                                              child: Icon(
                                                Icons.person,
                                                size: 45.sp,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(width: 13.w),

                                      // بيانات العامل
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            // اسم العامل
                                            Text(
                                              employee.name,
                                              maxLines: 2,
                                              overflow:
                                              TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontWeight:
                                                FontWeight.w900,
                                                fontSize: 17.sp,
                                                fontFamily: 'Cairo',
                                                color: const Color(
                                                  0xff292D32,
                                                ),
                                              ),
                                            ),

                                            SizedBox(height: 7.h),

                                            // القسم
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.work_outline_rounded,
                                                  size: 17.sp,
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                ),
                                                SizedBox(width: 5.w),
                                                Expanded(
                                                  child: Text(
                                                    employee.department.isNotEmpty
                                                        ? employee.department
                                                        : 'غير محدد',
                                                    maxLines: 1,
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13.sp,
                                                      fontWeight:
                                                      FontWeight.w700,
                                                      fontFamily: 'Cairo',
                                                      color: const Color(
                                                        0xff686868,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            SizedBox(height: 8.h),

                                            // الرقم الوظيفي من employees.employee_number
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                                vertical: 4.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xffF5F0EA,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(
                                                  8.r,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.badge_outlined,
                                                    size: 16.sp,
                                                    color: Theme.of(context)
                                                        .primaryColor,
                                                  ),
                                                  SizedBox(width: 5.w),
                                                  Text(
                                                    'رقم الموظف: ${employee.employeeNumber}',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                      FontWeight.w800,
                                                      fontFamily: 'Cairo',
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            SizedBox(height: 9.h),

                                            // رقم الهاتف قابل للضغط
                                            InkWell(
                                              onTap: () {
                                                _callEmployee(
                                                  employee.phone,
                                                );
                                              },
                                              borderRadius:
                                              BorderRadius.circular(8.r),
                                              child: Padding(
                                                padding:
                                                EdgeInsets.symmetric(
                                                  vertical: 3.h,
                                                  horizontal: 2.w,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.phone_in_talk,
                                                      size: 18.sp,
                                                      color: const Color(
                                                        0xff39734A,
                                                      ),
                                                    ),
                                                    SizedBox(width: 7.w),
                                                    Expanded(
                                                      child: Text(
                                                        employee.phone.isNotEmpty
                                                            ? employee.phone
                                                            : 'لا يوجد رقم هاتف',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 13.sp,
                                                          fontWeight:
                                                          FontWeight.w700,
                                                          fontFamily: 'Cairo',
                                                          color: const Color(
                                                            0xff39734A,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Icon(
                                                      Icons.call,
                                                      size: 16.sp,
                                                      color: const Color(
                                                        0xff39734A,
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
          );
        },
      ),
    );
  }
}
