
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import 'cubit.dart';
import 'state.dart';

class LoadingHistoryView extends StatelessWidget {
  const LoadingHistoryView({super.key});

  static const Color primary = Color(0xFF5A3A22);
  static const Color gold = Color(0xFFC49A55);
  static const Color background = Color(0xFFF5F3F0);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoadingHistoryCubit()
        ..initializeDateLocale()
        ..getCars(),
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'سجل تحميلات السيارات',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: BlocBuilder<LoadingHistoryCubit, LoadingHistoryState>(
          builder: (context, state) {
            final cubit = context.read<LoadingHistoryCubit>();

            return Column(
              children: [
                _buildFilters(state, cubit),
                Expanded(
                  child: _buildDaysList(state, cubit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilters(
      LoadingHistoryState state,
      LoadingHistoryCubit cubit,
      ) {
    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تصفية التحميلات',
            style: TextStyle(
              color: primary,
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: state.selectedMonth,
                  decoration: _filterDecoration('الشهر'),
                  isExpanded: true,
                  items: List.generate(12, (index) {
                    final month = index + 1;

                    return DropdownMenuItem(
                      value: month,
                      child: Text(
                        DateFormat.MMMM('ar').format(
                          DateTime(state.selectedYear, month),
                        ),
                        style: TextStyle(fontSize: 13.sp),
                      ),
                    );
                  }),
                  onChanged: (value) {
                    if (value != null) {
                      cubit.changeMonth(value);
                    }
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: state.selectedYear,
                  decoration: _filterDecoration('السنة'),
                  isExpanded: true,
                  items: List.generate(10, (index) {
                    final year = DateTime.now().year - index;

                    return DropdownMenuItem(
                      value: year,
                      child: Text(
                        year.toString(),
                        style: TextStyle(fontSize: 13.sp),
                      ),
                    );
                  }),
                  onChanged: (value) {
                    if (value != null) {
                      cubit.changeYear(value);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _filterDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: primary),
      filled: true,
      fillColor: background,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 10.w,
        vertical: 8.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildDaysList(
      LoadingHistoryState state,
      LoadingHistoryCubit cubit,
      ) {
    if (state.isLoading && state.cars.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: primary),
      );
    }

    if (state.errorMessage != null && state.cars.isEmpty) {
      return _buildError(state.errorMessage!);
    }

    final days = _getDays(state);

    if (days.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 65.sp,
              color: gold,
            ),
            SizedBox(height: 12.h),
            Text(
              'لا توجد تحميلات في هذا الشهر',
              style: TextStyle(
                color: primary,
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final date = days[index];

        final isExpanded = state.expandedDate != null &&
            DateUtils.isSameDay(state.expandedDate, date);

        final dayCars = state.cars.where((car) {
          final createdAt = DateTime.tryParse(
            car['created_at']?.toString() ?? '',
          );

          return createdAt != null &&
              DateUtils.isSameDay(createdAt, date);
        }).toList();

        return _buildDayCard(
          date: date,
          isExpanded: isExpanded,
          cars: dayCars,
          state: state,
          onTap: () => cubit.toggleDate(date),
        );
      },
    );
  }

  List<DateTime> _getDays(LoadingHistoryState state) {
    final Map<String, DateTime> uniqueDays = {};

    for (final car in state.cars) {
      final createdAt = DateTime.tryParse(
        car['created_at']?.toString() ?? '',
      );

      if (createdAt == null) continue;

      final date = DateTime(
        createdAt.year,
        createdAt.month,
        createdAt.day,
      );

      final key = '${date.year}-${date.month}-${date.day}';
      uniqueDays[key] = date;
    }

    final days = uniqueDays.values.toList()
      ..sort((a, b) => b.compareTo(a));

    return days;
  }

  Widget _buildDayCard({
    required DateTime date,
    required bool isExpanded,
    required List<Map<String, dynamic>> cars,
    required LoadingHistoryState state,
    required VoidCallback onTap,
  }) {
    final isToday = DateUtils.isSameDay(date, DateTime.now());

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isExpanded ? gold : Colors.transparent,
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.all(15.w),
              child: Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.calendar_month,
                      color: primary,
                      size: 25.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat(
                            'EEEE d MMMM yyyy',
                            'ar',
                          ).format(date),
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Text(
                          '${cars.length} تحميل',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isToday)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'اليوم',
                        style: TextStyle(
                          color: primary,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  SizedBox(width: 8.w),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: primary,
                    size: 27.sp,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.grey.shade200),
            if (state.isLoading)
              Padding(
                padding: EdgeInsets.all(20.w),
                child: const CircularProgressIndicator(
                  color: primary,
                ),
              )
            else if (state.errorMessage != null)
              Padding(
                padding: EdgeInsets.all(15.w),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              )
            else if (cars.isEmpty)
                Padding(
                  padding: EdgeInsets.all(18.w),
                  child: Text(
                    'لا توجد تحميلات في هذا اليوم',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13.sp,
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Column(
                    children: cars.map((car) {
                      final carId = (car['id'] as num).toInt();
                      final items = state.itemsByCarId[carId] ?? [];

                      return _buildCarDetails(
                        car: car,
                        items: items,
                      );
                    }).toList(),
                  ),
                ),
          ],
        ],
      ),
    );
  }


  Widget _buildCarDetails({
    required Map<String, dynamic> car,
    required List<Map<String, dynamic>> items,
  }) {
    final productNames = items
        .map((item) => item['product_name']?.toString() ?? '')
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .toList();

    // حساب إجمالي عدد البالتات
    final totalPallets = items.fold<int>(
      0,
          (total, item) =>
      total + ((item['quantity'] as num?)?.toInt() ?? 0),
    );

    // تاريخ ووقت التحميل
    final loadedAt = DateTime.tryParse(
      car['loaded_at']?.toString() ?? '',
    )?.toLocal();

    final loadingDate = loadedAt == null
        ? 'غير محدد'
        : DateFormat('yyyy/MM/dd - hh:mm a', 'ar').format(loadedAt);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 9.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: gold.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.business,
                color: primary,
                size: 20.sp,
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  car['company_name']?.toString() ?? 'بدون اسم شركة',
                  style: TextStyle(
                    color: primary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9.w,
                  vertical: 5.h,
                ),
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'أوردر #${car['order_number'] ?? ''}',
                  style: TextStyle(
                    color: primary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // تاريخ التحميل
          Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: gold,
                size: 18.sp,
              ),
              SizedBox(width: 7.w),
              Text(
                'تاريخ التحميل: $loadingDate',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 9.h),

          // الأصناف المحملة
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                color: gold,
                size: 18.sp,
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  productNames.isEmpty
                      ? 'لم يتم تسجيل أصناف'
                      : 'محمل: ${productNames.join('، ')}',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 9.h),

          // عدد البالتات
          Row(
            children: [
              Icon(
                Icons.layers_outlined,
                color: gold,
                size: 18.sp,
              ),
              SizedBox(width: 7.w),
              Text(
                'إجمالي البالتات: $totalPallets',
                style: TextStyle(
                  color: primary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 45,
            ),
            SizedBox(height: 10.h),
            Text(
              'حدث خطأ أثناء جلب التحميلات',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
