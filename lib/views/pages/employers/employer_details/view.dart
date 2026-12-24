
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/components/app_container_par.dart';
import '../../../../core/components/app_employer_icon.dart';
import '../../../../core/components/app_light_dark.dart';
import 'App/appHoliday.dart';
import 'App/appPenalties.dart';
import 'App/app_salary.dart';
import 'cubit.dart';
import 'state.dart';

class EmployerDetailsView extends StatefulWidget {
  final String? pass;
  final int employeeId;

  const EmployerDetailsView({
    super.key,
    this.pass,
    required this.employeeId,
  });

  @override
  State<EmployerDetailsView> createState() =>
      _EmployerDetailsViewState();
}

class _EmployerDetailsViewState extends State<EmployerDetailsView> {
  Map<String, dynamic>? employeeData;

  List<Map<String, dynamic>> penalties = [];

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);
  static const Color textColor = Color(0xff292D32);
  static const Color borderColor = Color(0xffEAE2DA);

  Future<void> getEmployeeData() async {
    try {
      final resp = await Supabase.instance.client
          .from('employees')
          .select()
          .eq('id', widget.employeeId)
          .single();

      if (!mounted) return;

      setState(() {
        employeeData = resp;
      });
    } catch (e) {
      debugPrint('getEmployeeData error: $e');
    }
  }

  Future<void> getPenalties() async {
    try {
      final resp = await Supabase.instance.client
          .from('penalties')
          .select()
          .eq('employee_id', widget.employeeId);

      if (!mounted) return;

      setState(() {
        penalties = List<Map<String, dynamic>>.from(resp);
      });
    } catch (e) {
      debugPrint('getPenalties error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getEmployeeData();
    getPenalties();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<EmployerDetailsCubit>(
          create: (context) {
            final cubit = EmployerDetailsCubit();
            cubit.loadEmployeeOrders(widget.employeeId);
            return cubit;
          },
        ),
        BlocProvider<EmployerSalaryCubit>(
          create: (context) {
            return EmployerSalaryCubit()
              ..loadSalary(widget.employeeId);
          },
        ),
      ],
      child: Builder(
        builder: (context) {
          final cubit = context.read<EmployerDetailsCubit>();

          return Scaffold(
            backgroundColor:
            Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.black87,
                ),
              ),
              title: Text(
                'تفاصيل الموظف',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),

            ),
            body: BlocBuilder<
                EmployerDetailsCubit,
                EmployerDetailsState>(
              builder: (context, state) {
                final orders = cubit.employeeOrders;

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    14.w,
                    8.h,
                    14.w,
                    22.h,
                  ),
                  children: [
                    AppContainerPar(),

                    SizedBox(height: 16.h),

                    _employeeHeader(),

                    SizedBox(height: 14.h),

                    SizedBox(height: 12.h),

                    // كروت بيانات الموظف
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withOpacity(0.035),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListView(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        children: [
                          // 1 - الموجود بالصندوق
                          AppEmployerIcon(
                            pass: 'wallet_employer.png',
                            title: 'الموجود بالصندوق',
                            subTitle:
                            employeeData?['box']?.toString() ??
                                '0',
                            subTitle2: 'رصيد الصندوق',
                          ),

                          Divider(
                            height: 16.h,
                            color: borderColor,
                          ),

                          // 2 - الإجازات
                          AppEmployerIcon(
                            pass: 'data_employer.png',
                            title: 'الإجازات',
                            subTitle:
                            employeeData?['holiday']
                                ?.toString() ??
                                'لا يوجد',
                            subTitle2: 'رصيد الإجازات',
                          ),

                          Divider(
                            height: 16.h,
                            color: borderColor,
                          ),

                          // 3 - الغيابات
                          AppEmployerIcon(
                            pass: 'x_employer.png',
                            title: 'الغيابات',
                            subTitle:
                            employeeData?['penalties_count']
                                ?.toString() ??
                                'لا يوجد',
                            subTitle2: 'هذا الشهر',
                          ),

                          Divider(
                            height: 16.h,
                            color: borderColor,
                          ),

                          // 4 - إجمالي الراتب
                          // قراءة مباشرة من total_salary
                          BlocBuilder<
                              EmployerSalaryCubit,
                              EmployerSalaryState>(
                            builder: (context, salaryState) {
                              final salaryCubit =
                              context.read<EmployerSalaryCubit>();

                              String totalSalary = '0';

                              if (salaryState
                              is EmployerSalarySuccessState &&
                                  salaryCubit.salary.isNotEmpty) {
                                totalSalary = salaryCubit
                                    .salary.first['total_salary']
                                    ?.toString() ??
                                    '0';
                              }

                              return AppEmployerIcon(
                                pass: 'wallet_employer.png',
                                title: 'الراتب الاجمالى',
                                subTitle: totalSalary,
                                subTitle2: 'إجمالي الراتب',
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 12.h),

                    // تفاصيل الراتب والبنود الديناميكية
                    BlocBuilder<
                        EmployerSalaryCubit,
                        EmployerSalaryState>(
                      builder: (context, salaryState) {
                        final salaryCubit =
                        context.read<EmployerSalaryCubit>();

                        if (salaryState
                        is EmployerSalaryLoadingState ||
                            salaryState
                            is EmployerSalaryInitialState) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (salaryState
                        is EmployerSalaryErrorState) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(15.w),
                              child: Text(
                                'تعذر تحميل تفاصيل الراتب',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  color: Colors.red,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          );
                        }

                        return AppSalary(
                          salary: salaryCubit.salary,
                          salaryItems: salaryCubit.salaryItems,
                          salaryItemTypes: salaryCubit.salaryItemTypes,
                          salaryKey: cubit.salaryKey,
                        );
                      },
                    ),

                    SizedBox(height: 19.h),

                    AppHoliday(
                      employeeId: widget.employeeId,
                      tileKey: cubit.holidayKey,
                    ),

                    SizedBox(height: 9.h),

                    AppPenalties(
                      penalties: penalties,
                      tileKey: cubit.penaltiesKey,
                    ),

                    SizedBox(height: 15.h),

                    _buildOrdersSection(
                      context: context,
                      cubit: cubit,
                      state: state,
                      orders: orders,
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  // بيانات الموظف
  Widget _employeeHeader() {
    final name =
        employeeData?['name']?.toString() ?? 'موظف جديد';

    final phone =
        employeeData?['phone']?.toString() ?? 'ادخل رقم الهاتف';

    final image =
        employeeData?['image']?.toString() ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: gold,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: AppImage(
                    path: image,
                    height: 78.h,
                    width: 78.w,
                  ),
                ),
              ),

              SizedBox(width: 14.w),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),

                    SizedBox(height: 5.h),

                    Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 15.sp,
                          color: gold,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          'الرقم الوظيفي: ${widget.employeeId}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 5.h),

                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 15.sp,
                          color: gold,
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Text(
                            phone,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.sp,
                              color: textColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 15.h),

          Container(
            height: 1,
            color: borderColor,
          ),

          SizedBox(height: 12.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.business_center_outlined,
                size: 16.sp,
                color: gold,
              ),
              SizedBox(width: 7.w),
              Text(
                'ملف الموظف',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // قسم التعليمات
  Widget _buildOrdersSection({
    required BuildContext context,
    required EmployerDetailsCubit cubit,
    required EmployerDetailsState state,
    required List<Map<String, dynamic>> orders,
  }) {
    final count = orders.length;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ExpansionTileCard(
        key: cubit.order,
        onExpansionChanged: (isExpanded) {
          if (isExpanded) {
            Future.delayed(
              const Duration(milliseconds: 350),
                  () {
                final tileContext =
                    cubit.order.currentContext;

                if (tileContext != null && mounted) {
                  Scrollable.ensureVisible(
                    tileContext,
                    duration:
                    const Duration(milliseconds: 450),
                    curve: Curves.easeInOut,
                  );
                }
              },
            );
          }
        },
        baseColor: Theme.of(context).cardColor,
        expandedColor: Theme.of(context).cardColor,
        elevation: 0,
        contentPadding:
        EdgeInsets.symmetric(horizontal: 15.w),
        title: Row(
          children: [
            Container(
              height: 43.w,
              width: 43.w,
              decoration: BoxDecoration(
                color: const Color(0xffF6EFE5),
                borderRadius: BorderRadius.circular(13.r),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: primary,
                size: 23.sp,
              ),
            ),

            SizedBox(width: 11.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'تعليمات الموظف',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w900,
                      color: primary,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  Text(
                    'التوجيهات والرسائل المرسلة إليه',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 6.h,
              ),
              decoration: BoxDecoration(
                color: count > 0
                    ? const Color(0xffF8EDDC)
                    : const Color(0xffF0F0F0),
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w900,
                  color: count > 0 ? primary : Colors.grey,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              13.w,
              0,
              13.w,
              14.h,
            ),
            child: Column(
              children: [
                Container(
                  height: 1,
                  color: borderColor,
                ),

                SizedBox(height: 13.h),

                if (state is EmployerOrdersLoadingState)
                  _ordersLoading(),

                if (state is EmployerOrdersErrorState)
                  _ordersError(state.message),

                if (state is EmployerOrdersSuccessState &&
                    orders.isEmpty)
                  _emptyOrders(),

                if (state is EmployerOrdersSuccessState &&
                    orders.isNotEmpty)
                  ...orders.map((item) => _orderCard(item)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ordersLoading() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 28.h),
      child: Column(
        children: [
          SizedBox(
            height: 27.w,
            width: 27.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2.5,
              color: gold,
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            'جاري تحميل التعليمات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ordersError(String message) {
    return Padding(
      padding: EdgeInsets.all(15.w),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: Colors.red.shade400,
            size: 34.sp,
          ),

          SizedBox(height: 8.h),

          Text(
            'تعذر تحميل التعليمات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),

          SizedBox(height: 5.h),

          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyOrders() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 27.h),
      child: Column(
        children: [
          Container(
            height: 65.w,
            width: 65.w,
            decoration: const BoxDecoration(
              color: Color(0xffF7F2EB),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: gold,
              size: 32.sp,
            ),
          ),

          SizedBox(height: 11.h),

          Text(
            'لا توجد تعليمات حالياً',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            'ستظهر هنا أي تعليمات جديدة موجهة للموظف',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة التعليمة
  Widget _orderCard(Map<String, dynamic> item) {
    final title = item['title']?.toString() ?? '';
    final textValue = item['text']?.toString() ?? '';
    final contentValue =
        item['content']?.toString() ?? '';

    final content =
    textValue.trim().isNotEmpty
        ? textValue
        : contentValue;

    final createdAt = DateTime.tryParse(
      item['created_at']?.toString() ?? '',
    );

    String dateText = 'تاريخ الإرسال غير متاح';

    if (createdAt != null) {
      final localDate = createdAt.toLocal();

      dateText =
      '${localDate.year}/${localDate.month.toString().padLeft(2, '0')}/${localDate.day.toString().padLeft(2, '0')}'
          '  •  '
          '${localDate.hour.toString().padLeft(2, '0')}:${localDate.minute.toString().padLeft(2, '0')}';
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 11.h),
      decoration: BoxDecoration(
        color: const Color(0xffFCFAF7),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xffE9DED2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 4.h,
            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(16.r),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(13.w),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 37.w,
                      width: 37.w,
                      decoration: BoxDecoration(
                        color: const Color(0xffF2E7D8),
                        borderRadius:
                        BorderRadius.circular(11.r),
                      ),
                      child: Icon(
                        Icons.description_outlined,
                        color: primary,
                        size: 20.sp,
                      ),
                    ),

                    SizedBox(width: 9.w),

                    Expanded(
                      child: Text(
                        title.trim().isEmpty
                            ? 'تعليمات جديدة'
                            : title,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900,
                          color: primary,
                        ),
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffF5EBDD),
                        borderRadius:
                        BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'خاصة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xff98631F),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 13.h),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(11.r),
                  ),
                  child: Text(
                    content.trim().isEmpty
                        ? 'لا يوجد محتوى لهذه التعليمة'
                        : content,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.sp,
                      height: 1.9,
                      color: const Color(0xff4E4A45),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                SizedBox(height: 11.h),

                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: gold,
                      size: 15.sp,
                    ),

                    SizedBox(width: 6.w),

                    Text(
                      dateText,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.sp,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
