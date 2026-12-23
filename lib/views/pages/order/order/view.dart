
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

  static const Color primary = Color(0xff5A3A22);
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
                  color: Theme.of(context).primaryColor,
                  fontFamily: 'Cairo',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 10.h,
              ),
              child: Column(
                children: [
                  AppContainerPar(),
                  SizedBox(height: 16.h),

                  _buildPageHeader(context),

                  SizedBox(height: 14.h),

                  Expanded(
                    child: BlocBuilder<OrderCubit, OrderState>(
                      builder: (context, state) {
                        final cubit = context.read<OrderCubit>();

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
                            padding: EdgeInsets.only(bottom: 20.h),
                            children: [
                              _buildSection(
                                context: context,
                                title: 'تعليمات الشركة العامة',
                                subtitle: 'التعليمات الموجهة لجميع العاملين',
                                icon: Icons.business_outlined,
                                color: const Color(0xff75A9A0),
                                orders: companyOrders,
                                emptyMessage:
                                'لا توجد تعليمات عامة من الشركة',
                              ),

                              SizedBox(height: 14.h),

                              _buildSection(
                                context: context,
                                title: 'تعليمات القسم والوردية',
                                subtitle: 'التعليمات الخاصة بقسمك أو ورديتك',
                                icon: Icons.groups_outlined,
                                color: const Color(0xff83A8D0),
                                orders: departmentOrders,
                                emptyMessage:
                                'لا توجد تعليمات تخص القسم أو الوردية',
                              ),

                              SizedBox(height: 14.h),

                              _buildSection(
                                context: context,
                                title: 'تعليمات الدكتور',
                                subtitle: 'التعليمات المرسلة إليك مباشرة',
                                icon: Icons.person_outline,
                                color: const Color(0xffB39ACF),
                                orders: doctorOrders,
                                emptyMessage:
                                'لا توجد تعليمات واردة من الدكتور',
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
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

  Widget _buildPageHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 15.w,
        vertical: 13.h,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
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
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'تابع التعليمات الخاصة بالعمل',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.sp,
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<OrderModel> orders,
    required String emptyMessage,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 21.sp,
                ),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10.sp,
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${orders.length}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          Divider(
            height: 1,
            color: color.withValues(alpha: 0.25),
          ),

          SizedBox(height: 10.h),

          if (orders.isEmpty)
            _buildEmptyMessage(
              context,
              emptyMessage,
              color,
            )
          else
            ...List.generate(
              orders.length,
                  (index) => Padding(
                padding: EdgeInsets.only(
                  bottom: index == orders.length - 1 ? 0 : 10.h,
                ),
                child: _buildInstruction(
                  context,
                  orders[index],
                  color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyMessage(
      BuildContext context,
      String message,
      Color color,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 15.h,
        horizontal: 10.w,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10.r),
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
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(
      BuildContext context,
      OrderModel order,
      Color color,
      ) {
    final textColor =
        Theme.of(context).textTheme.bodyMedium?.color;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(11.r),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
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
              color: Theme.of(context).primaryColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            order.displayContent,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.sp,
              height: 1.8,
              color: textColor,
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
                    color: textColor?.withValues(alpha: 0.65),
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
                  color: textColor?.withValues(alpha: 0.65),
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
