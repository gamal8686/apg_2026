
import 'package:company_apg_2026/core/components/app_doctor.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/state.dart';
import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:expansion_tile_card/expansion_tile_card.dart';
import 'package:flutter/services.dart';
import 'cubit.dart';

class DoctorView extends StatefulWidget {
  const DoctorView({super.key});

  @override
  State<DoctorView> createState() => _DoctorViewState();
}

class _DoctorViewState extends State<DoctorView> {
  final Color primary = const Color(0xff5A3A22);
  final Color gold = const Color(0xffC49A55);

  String _formatMoney(double value) {
    final parts = value.toStringAsFixed(2).split('.');

    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );

    return '$whole.${parts[1]}';
  }

  void _showOrderOptions() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: const Color(0xffF5F3F0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
            title: Text(
              'إرسال تعليمات',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _orderOption(
                  icon: Icons.campaign_rounded,
                  title: 'رسالة عامة',
                  subtitle: 'إرسال تعليمات لجميع موظفي الشركة',
                  onTap: () {
                    Navigator.pop(dialogContext);
                    goTo(const AddOrderView());
                  },
                ),
                SizedBox(height: 12.h),
                _orderOption(
                  icon: Icons.person_search_rounded,
                  title: 'رسالة لموظف معين',
                  subtitle: 'اختيار موظف لإرسال تعليمات خاصة له',
                  onTap: () {
                    Navigator.pop(dialogContext);
                    goTo(
                      const SalaryDoctorView(
                        isSelectingEmployee: true,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _orderOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(13.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: gold.withOpacity(0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 43.w,
              height: 43.w,
              decoration: BoxDecoration(
                color: const Color(0xffF5F3F0),
                borderRadius: BorderRadius.circular(11.r),
              ),
              child: Icon(
                icon,
                color: gold,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.sp,
                      color: const Color(0xff806044),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: gold,
              size: 17.sp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // الـ Cubit بيبدأ التحميل والـ Realtime من الـ constructor.
      // ممنوع نكرر getDoctorData أو subscribeToDoctorUpdates هنا.
      create: (context) => DoctorCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<DoctorCubit>();

          return PopScope(
            canPop: false,
            child: Scaffold(
              backgroundColor: const Color(0xffF5F3F0),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    // Doctor Header
                    BlocBuilder<DoctorCubit, DoctorState>(
                      builder: (context, state) {
                        final cubit = context.read<DoctorCubit>();

                        if (state is DoctorLoadingState) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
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
                              colors: [
                                primary,
                                const Color(0xff806044),
                              ],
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

                              // Doctor Image
                              Container(
                                padding: EdgeInsets.all(4.r),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: gold,
                                    width: 3.w,
                                  ),
                                ),
                                child: ClipOval(
                                  child: cubit.doctorImage.isNotEmpty
                                      ? Image.network(
                                    cubit.doctorImage,
                                    height: 100.h,
                                    width: 100.w,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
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

                              // Doctor Name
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

                              // Job Title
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

                    // Departments Title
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

                    SizedBox(height: 10.h),

                    // Departments + Inventory Value Card
                    BlocBuilder<DoctorCubit, DoctorState>(
                      builder: (context, state) {
                        final cubit = context.read<DoctorCubit>();

                        if (state is DoctorLoadingState) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state is DoctorErrorState) {
                          return Center(
                            child: Text(
                              'حدث خطأ: ${state.message}',
                              style: const TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          );
                        }

                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                          child: Column(
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics:
                                const NeverScrollableScrollPhysics(),
                                itemCount: cubit.departments.length,
                                itemBuilder: (context, index) {
                                  final item = cubit.departments[index];

                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 10.h),
                                    child: AppDoctor(
                                      icon: item['icon'],
                                      text: item['title'],
                                      subtitle: item['subtitle'],
                                      subtitle2:
                                      item['subtitle_2']?.toString() ?? '',
                                      primary: primary,
                                      onTap: () => cubit.openDepartment(
                                        item['title'],
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // Inventory Value Card
                              Container(
                                width: double.infinity,
                                margin: EdgeInsets.only(bottom: 10.h),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 13.w,
                                  vertical: 12.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: gold.withOpacity(0.35),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primary.withOpacity(0.06),
                                      blurRadius: 7,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 43.w,
                                        height: 43.w,
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF5F3F0),
                                          borderRadius:
                                          BorderRadius.circular(10.r),
                                          border: Border.all(
                                            color: gold.withOpacity(0.4),
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.account_balance_wallet_outlined,
                                          color: gold,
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
                                              'القيمة النقدية لمخزون الزجاج',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w800,
                                                color: primary,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              '${_formatMoney(cubit.totalInventoryValue)} جنيه',
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                const Color(0xff39734A),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Icon(
                                        Icons.trending_up_rounded,
                                        color: gold,
                                        size: 21.sp,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 25.h),
                              // Salary Details
                              BlocBuilder<DoctorCubit, DoctorState>(
                                builder: (context, state) {
                                  final cubit = context.read<DoctorCubit>();

                                  return Padding(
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

                                        if (cubit.salaryError != null)
                                          Padding(
                                            padding: EdgeInsets.all(12.w),
                                            child: Text(
                                              'تعذر تحميل تفاصيل الراتب\n${cubit.salaryError}',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 12.sp,
                                                color: Colors.red,
                                              ),
                                            ),
                                          )
                                        else if (cubit.salaryDetails.isEmpty)
                                          Padding(
                                            padding: EdgeInsets.all(16.w),
                                            child: Text(
                                              'لا توجد بنود راتب مسجلة',
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 13.sp,
                                                color: primary,
                                              ),
                                            ),
                                          )
                                        else
                                          ...cubit.salaryDetails.map((item) {
                                            return _salaryRow(
                                              item['title']?.toString() ?? '',
                                              item['value']?.toString() ?? '0 جنيه',
                                              item['type']?.toString() ?? 'neutral',
                                            );
                                          }),

                                        const Divider(),

                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 13.h,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'إجمالي مرتب الدكتور',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 15.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: primary,
                                                ),
                                              ),
                                              Text(
                                                '${_formatMoney(cubit.doctorSalary)} جنيه',
                                                style: TextStyle(
                                                  fontFamily: 'Cairo',
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.w900,
                                                  color: const Color(0xff39734A),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),




                    SizedBox(height: 20.h),

                    // Send Instructions Button
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton.icon(
                          onPressed: _showOrderOptions,
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                          ),
                          label: Text(
                            'إرسال تعليمات',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            elevation: 2,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _salaryRow(String title, String value, String type) {
    Color valueColor;

    switch (type.toLowerCase()) {
      case 'addition':
        valueColor = const Color(0xff39734A);
        break;

      case 'deduction':
        valueColor = const Color(0xffC62828);
        break;

      default:
        valueColor = primary;
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 10.h,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14.sp,
                color: primary,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
