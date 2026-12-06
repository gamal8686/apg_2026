
import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/car/state.dart';
import 'package:company_apg_2026/views/pages/car/details_car/model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/components/app_container_par.dart';
import '../add_car/view.dart';

import 'cubit.dart';
import 'model.dart';

class CarView extends StatelessWidget {
  const CarView({super.key});

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);
  static const Color green = Color(0xff39734A);
  static const Color orange = Color(0xffC47A25);

  // تحويل الحجم إلى رقم بدون علامة عشرية
  static String _formatSize(num size) {
    return size.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarCubit(),
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: background,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: AppBack(
              pass: 'plus.svg',
              onTap: () {
                goTo(const AddCarView());
              },
            ),
          ),
          title: Text(
            'إدارة عربيات التحميل',
            style: TextStyle(
              color: primary,
              fontFamily: 'Cairo',
              fontSize: 19.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: BlocBuilder<CarCubit, CarState>(
          builder: (context, state) {
            final cubit = context.read<CarCubit>();

            if (state is CarLoadingState ||
                state is CarInitialState) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            if (state is CarErrorState) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Text(
                    state.error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.red,
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              color: primary,
              onRefresh: cubit.getCars,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                      child: Column(
                        children: [
                          const AppContainerPar(),
                          SizedBox(height: 18.h),
                          _header(),
                          SizedBox(height: 18.h),
                          _statistics(
                            carCount: cubit.car.length,
                            loadedCount: cubit.loadedCars.length,
                            waitingCount: cubit.waitingCars.length,
                            palletCount: cubit.car.fold<int>(
                              0,
                                  (total, item) =>
                              total + item.palletCount.toInt(),
                            ),
                          ),
                          SizedBox(height: 25.h),
                        ],
                      ),
                    ),
                  ),

                  // الشحنات التي تم تحميلها
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _sectionTitle(
                        title: 'الشحنات التي تم تحميلها',
                        count: cubit.loadedCars.length,
                        color: green,
                        icon: Icons.check_circle_outline,
                        onTap: () {
                         // goTo(const CompletedCarsView());
                        },
                      ),
                    ),
                  ),

                  if (cubit.loadedCars.isEmpty)
                    SliverToBoxAdapter(
                      child: _emptySection(
                        'لا توجد شحنات تم تحميلها',
                        Icons.inventory_outlined,
                        green,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            final car = cubit.loadedCars[index];

                            return _carCard(
                              car: car,
                              items: cubit.getItemsForCar(car.id),
                              cubit: cubit,
                              isLoaded: true,
                              context: context,
                            );
                          },
                          childCount: cubit.loadedCars.length,
                        ),
                      ),
                    ),

                  // الشحنات المنتظرة
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _sectionTitle(
                        title: 'الشحنات التي لم يتم تحميلها',
                        count: cubit.waitingCars.length,
                        color: orange,
                        icon: Icons.pending_actions_outlined,
                      ),
                    ),
                  ),

                  if (cubit.waitingCars.isEmpty)
                    SliverToBoxAdapter(
                      child: _emptySection(
                        'لا توجد شحنات في الانتظار',
                        Icons.hourglass_empty,
                        orange,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 30.h),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            final car = cubit.waitingCars[index];

                            return _carCard(
                              car: car,
                              items: cubit.getItemsForCar(car.id),
                              cubit: cubit,
                              isLoaded: false,
                              context: context,
                            );
                          },
                          childCount: cubit.waitingCars.length,
                        ),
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

  // Header
  static Widget _header() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff5A3A22),
            Color(0xff806044),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إدارة الشحنات اليومية',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 19.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 7.h),
                Text(
                  'متابعة السيارات المحملة والشحنات المنتظرة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.sp,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(13.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Icon(
              Icons.local_shipping_rounded,
              color: Colors.white,
              size: 34.sp,
            ),
          ),
        ],
      ),
    );
  }

  // Statistics
  static Widget _statistics({
    required int carCount,
    required int loadedCount,
    required int waitingCount,
    required int palletCount,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statCard(
                title: 'إجمالي السيارات',
                value: '$carCount',
                icon: Icons.local_shipping_outlined,
                color: primary,
                cardColor: const Color(0xffFDF0E9),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _statCard(
                title: 'إجمالي البالتات',
                value: '$palletCount',
                icon: Icons.inventory_2_outlined,
                color: green,
                cardColor: const Color(0xffE9F1E9),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: _statCard(
                title: 'تم تحميلها',
                value: '$loadedCount',
                icon: Icons.check_circle_outline,
                color: green,
                cardColor: const Color(0xffE9F1E9),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: _statCard(
                title: 'في الانتظار',
                value: '$waitingCount',
                icon: Icons.pending_actions_outlined,
                color: orange,
                cardColor: const Color(0xffFFF3E5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 21.sp),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.sp,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 9.h),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Section title
  static Widget _sectionTitle({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(
            color: color.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22.sp),
            SizedBox(width: 9.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 4.h,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 12.sp,
                ),
              ),
            ),
            if (onTap != null) ...[
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color,
                size: 14.sp,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Car card
  static Widget _carCard({
    required CarModel car,
    required List<DetailsCarModel> items,
    required CarCubit cubit,
    required bool isLoaded,
    required BuildContext context,
  }) {
    final Color statusColor = isLoaded ? green : orange;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // بيانات الشركة ورقم الأوردر
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.business_outlined,
                        color: primary,
                        size: 23.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            car.companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                          Text(
                            'رقم الأوردر: ${car.orderNumber}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'حذف الشحنة',
                      onPressed: () {
                        _confirmDelete(
                          context: context,
                          onConfirm: () {
                            cubit.deleteCar(car.id);
                          },
                        );
                      },
                      icon: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade400,
                        size: 23.sp,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 13.h),
                Divider(color: Colors.grey.shade200),
                SizedBox(height: 12.h),

                // ملخص كل صنف بشكل مستقل
                if (items.isNotEmpty) ...[
                  Text(
                    'ملخص الأصناف',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  ...List.generate(items.length, (index) {
                    final item = items[index];

                    return Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 9.h),
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xffFCFBF9),
                        borderRadius: BorderRadius.circular(11.r),
                        border: Border.all(
                          color: gold.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.inventory_2_outlined,
                                  title: 'عدد البالتات',
                                  value: '${item.quantity}',
                                ),
                              ),
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.water_drop_outlined,
                                  title: 'الحجم',
                                  value: '${_formatSize(item.qualityMl)} مل',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _infoItem(
                          icon: Icons.inventory_2_outlined,
                          title: 'إجمالي البالتات',
                          value: '${car.palletCount}',
                        ),
                      ),
                      Expanded(
                        child: _infoItem(
                          icon: Icons.water_drop_outlined,
                          title: 'الأحجام',
                          value:
                          '${car.quantityMl.replaceAll(RegExp(r'\.0\b'), '')} مل',
                        ),
                      ),
                    ],
                  ),
                ],

                SizedBox(height: 14.h),

                // العنوان
                _detailRow(
                  icon: Icons.location_on_outlined,
                  title: 'العنوان',
                  value: car.address,
                ),

                SizedBox(height: 9.h),

                // تاريخ التسجيل
                _detailRow(
                  icon: Icons.calendar_month_outlined,
                  title: 'تاريخ التسجيل',
                  value: DateFormat(
                    'yyyy/MM/dd - hh:mm a',
                  ).format(car.createdAt.toLocal()),
                ),

                // تفاصيل كل صنف بشكل مستقل
                if (items.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  ...List.generate(
                    items.length,
                        (index) {
                      final item = items[index];

                      return _itemCard(
                        item: item,
                        index: index + 1,
                      );
                    },
                  ),
                ],

                SizedBox(height: 8.h),

                // التعليمات والملاحظات
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xffF8F5F0),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            color: primary,
                            size: 18.sp,
                          ),
                          SizedBox(width: 7.w),
                          Text(
                            'تعليمات وملاحظات',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        car.notes.isEmpty ? 'لا توجد ملاحظات' : car.notes,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.sp,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // أزرار حالة الشحنة
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xffFAF9F7),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(18.r),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _statusButton(
                    title: 'تم التحميل',
                    icon: Icons.check_circle_outline,
                    color: green,
                    selected: isLoaded,
                    onTap: () {
                      if (!isLoaded) {
                        _confirmStatusChange(
                          context: context,
                          title: 'تأكيد تحميل الشحنة',
                          message: 'هل تؤكد أن هذه الشحنة تم تحميلها؟',
                          onConfirm: () {
                            cubit.updateCarStatus(
                              carId: car.id,
                              status: 'loaded',
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: _statusButton(
                    title: 'لم يتم التحميل',
                    icon: Icons.pending_actions_outlined,
                    color: orange,
                    selected: !isLoaded,
                    onTap: () {
                      if (isLoaded) {
                        _confirmStatusChange(
                          context: context,
                          title: 'إرجاع الشحنة للانتظار',
                          message: 'هل تريد إرجاع الشحنة إلى قسم الانتظار؟',
                          onConfirm: () {
                            cubit.updateCarStatus(
                              carId: car.id,
                              status: 'waiting',
                            );
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // كارت الصنف
  static Widget _itemCard({
    required DetailsCarModel item,
    required int index,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: const Color(0xffFCFBF9),
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(
          color: gold.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  '$index',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Text(
                  item.productName,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 13.h),

          // عدد البالتات والحجم لنفس الصنف
          Row(
            children: [
              Expanded(
                child: _itemInfo(
                  title: 'عدد البالتات',
                  value: '${item.quantity}',
                  icon: Icons.inventory_2_outlined,
                  highlight: true,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _itemInfo(
                  title: 'الحجم',
                  value: '${_formatSize(item.qualityMl)} مل',
                  icon: Icons.water_drop_outlined,
                  highlight: true,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),
          Divider(color: Colors.grey.shade200),
          SizedBox(height: 8.h),

          Row(
            children: [
              Expanded(
                child: _itemInfo(
                  title: 'زجاجة / عبوة',
                  value: '${item.bottlesPerPackage}',
                  icon: Icons.science_outlined,
                ),
              ),
              Expanded(
                child: _itemInfo(
                  title: 'إجمالي الزجاجات',
                  value: '${item.totalBottles}',
                  icon: Icons.water_drop,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ملخص البالتات والأحجام
  static Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: gold, size: 21.sp),
        SizedBox(width: 7.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // بيانات الصنف
  static Widget _itemInfo({
    required String title,
    required String value,
    required IconData icon,
    bool highlight = false,
  }) {
    final color = highlight ? green : primary;

    return Row(
      children: [
        Icon(
          icon,
          color: highlight ? green : gold,
          size: 17.sp,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 9.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // زر حالة الشحنة
  static Widget _statusButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(11.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(11.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(
              color: color.withValues(alpha: selected ? 0 : 0.35),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : color,
                size: 17.sp,
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // تفاصيل عامة
  static Widget _detailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: gold, size: 18.sp),
        SizedBox(width: 8.w),
        Text(
          '$title: ',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'غير مسجل' : value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.sp,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // حالة عدم وجود سيارات
  static Widget _emptySection(
      String message,
      IconData icon,
      Color color,
      ) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 35.sp,
            color: color.withValues(alpha: 0.7),
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            textAlign: TextAlign.center,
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

  // تأكيد الحذف
  static void _confirmDelete({
    required BuildContext context,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: const Text(
            'تأكيد الحذف',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          content: const Text(
            'هل أنت متأكد من حذف هذه الشحنة؟',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: primary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                onConfirm();
              },
              child: const Text(
                'حذف',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // تأكيد تغيير الحالة
  static void _confirmStatusChange({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: primary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                onConfirm();
              },
              child: const Text(
                'تأكيد',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
