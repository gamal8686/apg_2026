
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_divider.dart';
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_light_dark.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/order/order/cubit.dart';
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'model.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<OrderCubit>();

          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: AppBack(
                  pass: 'plus.svg',
                  onTap: () {
                    goTo(AddOrderView());
                  },
                ),
              ),
              title: Text(
                'إدارة التعليمات',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontFamily: 'Cairo',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              actions: [
                AppLightDark(),
              ],
            ),

            body: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 8.h,
              ),
              child: Column(
                children: [
                  AppContainerPar(),

                  SizedBox(height: 18.h),

                  Expanded(
                    child: BlocBuilder<OrderCubit, OrderState>(
                      builder: (context, state) {
                        if (state is OrderLoadingState ||
                            state is OrderInitialState) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state is OrderErrorState) {
                          return _buildError(
                            context,
                            cubit,
                            state.message,
                          );
                        }

                        return _buildOrders(context, cubit);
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

  // جميع أقسام التعليمات
  Widget _buildOrders(BuildContext context, OrderCubit cubit) {
    return RefreshIndicator(
      onRefresh: cubit.getOrders,
      color: Theme.of(context).primaryColor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 25.h),
        children: [
          SizedBox(height: 5.h),

          Text(
            'التعليمات والتنبيهات',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 21.sp,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).primaryColor,
            ),
          ),

          SizedBox(height: 4.h),

          Text(
            'تابع آخر التعليمات والتنبيهات الخاصة بالعمل',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withValues(alpha: 0.65),
            ),
          ),

          SizedBox(height: 15.h),

          const AppDivider(),

          SizedBox(height: 16.h),

          // التعليمات العامة
          _buildSection(
            context,
            title: 'التعليمات العامة',
            subtitle: 'تعليمات موجهة لجميع موظفي الشركة',
            icon: Icons.campaign_outlined,
            color: Theme.of(context).primaryColor,
            orders: cubit.generalOrders,
          ),

          // تعليمات القسم
          _buildSection(
            context,
            title: 'تعليمات القسم',
            subtitle: 'تعليمات خاصة بالقسم الذي تعمل به',
            icon: Icons.business_outlined,
            color: Colors.teal,
            orders: cubit.departmentOrders,
          ),

          // تعليمات الوردية
          _buildSection(
            context,
            title: 'تعليمات الوردية',
            subtitle: 'تعليمات خاصة بالوردية التي تعمل بها',
            icon: Icons.schedule_rounded,
            color: Colors.blue,
            orders: cubit.shiftOrders,
          ),

          // التعليمات الشخصية
          _buildSection(
            context,
            title: 'تعليمات من الدكتور',
            subtitle: 'رسائل وتعليمات موجهة إليك بشكل شخصي',
            icon: Icons.person_outline_rounded,
            color: Colors.orange.shade800,
            orders: cubit.doctorOrders,
          ),
        ],
      ),
    );
  }

  // القسم الواحد
  Widget _buildSection(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required List<OrderModel> orders,
      }) {
    final primary = Theme.of(context).primaryColor;

    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(13.r),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23.sp,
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
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        color: primary,
                      ),
                    ),

                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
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

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '${orders.length}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          if (orders.isEmpty)
            _buildSectionEmpty(context, color)
          else
            ...orders.map(
                  (order) => Padding(
                padding: EdgeInsets.only(bottom: 11.h),
                child: _orderCard(
                  context,
                  order,
                  sectionColor: color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // لا توجد تعليمات في القسم
  Widget _buildSectionEmpty(BuildContext context, Color color) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 15.h,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: color.withValues(alpha: 0.13),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_none_rounded,
            color: color.withValues(alpha: 0.65),
            size: 21.sp,
          ),

          SizedBox(width: 9.w),

          Expanded(
            child: Text(
              'لا توجد تعليمات حاليًا',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.65),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة التعليمات
  Widget _orderCard(
      BuildContext context,
      OrderModel order, {
        required Color sectionColor,
      }) {
    final primary = Theme.of(context).primaryColor;

    final isPersonal = order.targetType == 'employee';

    final isExpired = order.expiresAt != null &&
        order.expiresAt!.isBefore(DateTime.now());

    final cardColor = Theme.of(context).cardColor;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: sectionColor.withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: sectionColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    isPersonal ? 'تعليمات شخصية' : 'تعليمات العمل',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w800,
                      color: sectionColor,
                    ),
                  ),
                ),

                const Spacer(),

                Icon(
                  isPersonal
                      ? Icons.person_outline
                      : Icons.campaign_outlined,
                  color: sectionColor.withValues(alpha: 0.7),
                  size: 21.sp,
                ),
              ],
            ),

            SizedBox(height: 13.h),

            Text(
              order.displayTitle,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17.sp,
                fontWeight: FontWeight.w900,
                color: primary,
              ),
            ),

            SizedBox(height: 7.h),

            Text(
              order.displayContent,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14.sp,
                height: 1.8,
                fontWeight: FontWeight.w500,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color,
              ),
            ),

            SizedBox(height: 14.h),

            Divider(
              height: 1,
              color: primary.withValues(alpha: 0.12),
            ),

            SizedBox(height: 10.h),

            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 17.sp,
                  color: primary.withValues(alpha: 0.65),
                ),

                SizedBox(width: 6.w),

                Expanded(
                  child: Text(
                    _formatDate(order.createdAt),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: primary.withValues(alpha: 0.75),
                    ),
                  ),
                ),

                if (order.expiresAt != null && !isExpired)
                  _expiryLabel(order.expiresAt!, primary),
              ],
            ),

            if (order.text.trim().isNotEmpty) ...[
              SizedBox(height: 8.h),

              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 16.sp,
                    color: primary.withValues(alpha: 0.65),
                  ),

                  SizedBox(width: 6.w),

                  Expanded(
                    child: Text(
                      'المرسل: ${order.text}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: primary.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // مدة الصلاحية
  Widget _expiryLabel(DateTime expiresAt, Color primary) {
    final remaining = expiresAt.difference(DateTime.now());

    final days = remaining.inDays;

    final label = days > 0
        ? 'متبقي $days يوم'
        : remaining.inHours > 0
        ? 'متبقي ${remaining.inHours} ساعة'
        : 'تنتهي قريبًا';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 4.h,
      ),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: Colors.orange.shade800,
        ),
      ),
    );
  }

  // حالة الخطأ
  Widget _buildError(
      BuildContext context,
      OrderCubit cubit,
      String message,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 45.sp,
            ),

            SizedBox(height: 10.h),

            Text(
              'حدث خطأ أثناء تحميل التعليمات',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                fontSize: 15.sp,
              ),
            ),

            SizedBox(height: 8.h),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.grey,
              ),
            ),

            SizedBox(height: 15.h),

            ElevatedButton.icon(
              onPressed: cubit.getOrders,
              icon: const Icon(Icons.refresh),
              label: const Text(
                'إعادة المحاولة',
                style: TextStyle(fontFamily: 'Cairo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'التاريخ غير متاح';

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final year = localDate.year;

    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/$year  -  $hour:$minute';
  }
}
