
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_light_dark.dart';
import 'package:company_apg_2026/views/pages/order/order/cubit.dart';
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'model.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  static const Color primary = Color(0xff80634F);
  static const Color gold = Color(0xffC49A55);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<OrderCubit>();

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              leading: AppBack(
                pass: 'arrow-left.svg',
                onTap: () => Navigator.pop(context),
              ),
              actions: [
                AppLightDark(),
              ],
              title: Text(
                'التعليمات',
                style: TextStyle(
                  color: primary,
                  fontFamily: 'Cairo',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: BlocBuilder<OrderCubit, OrderState>(
              builder: (context, state) {
                if (state is OrderLoadingState ||
                    state is OrderInitialState) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is OrderErrorState) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'تعذر تحميل التعليمات',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14.sp,
                            color: primary,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ElevatedButton(
                          onPressed: cubit.getOrders,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }

                final companyOrders =
                List<OrderModel>.from(cubit.generalOrders);

                final departmentOrders = <OrderModel>[
                  ...cubit.departmentOrders,
                  ...cubit.shiftOrders,
                ];

                final doctorOrders =
                List<OrderModel>.from(cubit.doctorOrders);

                _sortOrders(companyOrders);
                _sortOrders(departmentOrders);
                _sortOrders(doctorOrders);

                return RefreshIndicator(
                  onRefresh: cubit.getOrders,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: 14.w,
                      right: 14.w,
                      top: 10.h,
                      bottom: 150.h,
                    ),
                    children: [
                      AppContainerPar(),
                      SizedBox(height: 16.h),

                      _buildPageHeader(),

                      SizedBox(height: 14.h),

                      _buildExpandableSection(
                        title: 'تعليمات الشركة العامة',
                        subtitle: 'التعليمات الموجهة لجميع العاملين',
                        icon: Icons.business_outlined,
                        color: const Color(0xff75A9A0),
                        orders: companyOrders,
                        emptyMessage: 'لا توجد تعليمات عامة من الشركة',
                      ),

                      SizedBox(height: 12.h),

                      _buildExpandableSection(
                        title: 'تعليمات القسم والوردية',
                        subtitle: 'التعليمات الخاصة بقسمك أو ورديتك',
                        icon: Icons.groups_outlined,
                        color: const Color(0xff83A8D0),
                        orders: departmentOrders,
                        emptyMessage:
                        'لا توجد تعليمات تخص القسم أو الوردية',
                      ),

                      SizedBox(height: 12.h),

                      _buildExpandableSection(
                        title: 'تعليمات الدكتور',
                        subtitle: 'التعليمات المرسلة إليك مباشرة',
                        icon: Icons.person_outline,
                        color: const Color(0xffB39ACF),
                        orders: doctorOrders,
                        emptyMessage: 'لا توجد تعليمات واردة من الدكتور',
                      ),

                      SizedBox(height: 25.h),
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

  void _sortOrders(List<OrderModel> orders) {
    orders.sort((a, b) {
      final dateA = a.createdAt;
      final dateB = b.createdAt;

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateB.compareTo(dateA);
    });
  }

  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 15.w,
        vertical: 13.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xffFCFAF7),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: gold.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(9.w),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: primary,
              size: 23.sp,
            ),
          ),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'التعليمات والتحديثات',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: primary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'اضغط على القسم لعرض التعليمات الخاصة به',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.sp,
                    color: const Color(0xff8B7868),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<OrderModel> orders,
    required String emptyMessage,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xffFFFEFC),
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: color.withValues(alpha: 0.06),
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 5.h,
          ),
          childrenPadding: EdgeInsets.fromLTRB(
            12.w,
            0,
            12.w,
            12.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          maintainState: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${orders.length}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: color,
                size: 25.sp,
              ),
            ],
          ),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(9.w),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 21.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w900,
                        color: primary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.sp,
                        color: const Color(0xff958477),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: [
            Divider(
              height: 1,
              color: color.withValues(alpha: 0.25),
            ),
            SizedBox(height: 10.h),

            if (orders.isEmpty)
              _buildEmptyMessage(emptyMessage, color)
            else
              ...List.generate(
                orders.length,
                    (index) => Padding(
                  padding: EdgeInsets.only(
                    bottom: index == orders.length - 1 ? 0 : 10.h,
                  ),
                  child: _buildInstruction(
                    orders[index],
                    color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMessage(String message, Color color) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 15.h,
        horizontal: 10.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xffFAF8F5),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            color: color,
            size: 18.sp,
          ),
          SizedBox(width: 7.w),
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xff806F61),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(OrderModel order, Color color) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: const Color(0xffFAF8F5),
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.displayTitle,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
              color: primary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            order.displayContent,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.sp,
              height: 1.8,
              color: const Color(0xff514438),
            ),
          ),
          SizedBox(height: 9.h),
          Row(
            children: [
              Icon(
                Icons.person_outline,
                color: color,
                size: 15.sp,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  order.text,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.sp,
                    color: const Color(0xff8B7868),
                  ),
                ),
              ),
              Icon(
                Icons.access_time,
                color: color,
                size: 14.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                _formatDate(order.createdAt),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.sp,
                  color: const Color(0xff8B7868),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year - $hour:$minute';
  }
}
