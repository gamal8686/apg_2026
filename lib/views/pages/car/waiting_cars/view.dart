import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/components/app_back.dart';
import 'cubit.dart';
import 'state.dart';

class WaitingCarsView extends StatelessWidget {
  final bool fromDoctor;

  const WaitingCarsView({
    super.key,
    this.fromDoctor = false,
  });

  static const Color primary = Color(0xff5A3A22);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffF5F3F0);
  static const Color green = Color(0xff39734A);
  static const Color orange = Color(0xffC47A25);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WaitingCarsCubit(),
      child: WaitingCarsContent(fromDoctor: fromDoctor),
    );
  }
}

class WaitingCarsContent extends StatefulWidget {
  final bool fromDoctor;

  const WaitingCarsContent({
    super.key,
    required this.fromDoctor,
  });

  @override
  State<WaitingCarsContent> createState() => _WaitingCarsContentState();
}

class _WaitingCarsContentState extends State<WaitingCarsContent> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String formatDate(dynamic value) {
    if (value == null) return 'غير محدد';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return DateFormat('yyyy/MM/dd - hh:mm a', 'ar').format(date);
    } catch (_) {
      return value.toString();
    }
  }

  String valueOf(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'غير محدد';
    }
    return value.toString();
  }

  String totalBottles(Map<String, dynamic> item) {
    final quantity =
        num.tryParse(item['quantity']?.toString() ?? '') ?? 0;

    final bottles =
        num.tryParse(item['bottles_per_package']?.toString() ?? '') ?? 0;

    return (quantity * bottles).toStringAsFixed(0);
  }

  void confirmAction({
    required int carId,
    required String title,
    required String message,
    required String functionName,
    required String successMessage,
    Color actionColor = WaitingCarsView.green,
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
              color: WaitingCarsView.primary,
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
                  color: WaitingCarsView.primary,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                final success = await context
                    .read<WaitingCarsCubit>()
                    .performAction(
                  carId: carId,
                  functionName: functionName,
                );

                if (!mounted) return;

                // عند فشل العملية ستظهر رسالة الخطأ داخل الصفحة نفسها
                // مع زري الرجوع وإعادة التحميل؛ نعرض SnackBar للنجاح فقط.
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        successMessage,
                        style: const TextStyle(fontFamily: 'Cairo'),
                        textDirection: Directionality.of(context),
                      ),
                      backgroundColor: WaitingCarsView.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(
                'تأكيد',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: actionColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaitingCarsView.background,
      appBar: AppBar(
        backgroundColor: WaitingCarsView.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'سيارات الانتظار',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: widget.fromDoctor
            ? IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
        )
            : IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          _header(),
          _searchField(),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _header() {
    return BlocBuilder<WaitingCarsCubit, WaitingCarsState>(
      builder: (context, state) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 18.h,
          ),
          decoration: const BoxDecoration(
            color: WaitingCarsView.primary,
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(22),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.pending_actions_rounded,
                  color: Colors.white,
                  size: 27.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سجل سيارات الانتظار',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'عدد السيارات: ${state.cars.length}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white70,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 13.w,
                  vertical: 8.h,
                ),
                decoration: BoxDecoration(
                  color: WaitingCarsView.gold,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '${state.cars.length}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _searchField() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 15.h, 14.w, 8.h),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          context.read<WaitingCarsCubit>().filterCars(value);
        },
        textDirection: Directionality.of(context),
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13.sp,
        ),
        decoration: InputDecoration(
          hintText: 'ابحث باسم الشركة أو رقم الأوردر...',
          hintStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.sp,
            color: Colors.grey,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: WaitingCarsView.primary,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(vertical: 13.h),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _body() {
    return BlocBuilder<WaitingCarsCubit, WaitingCarsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: WaitingCarsView.primary,
            ),
          );
        }

        if (state.error != null) {
          final cubit = context.read<WaitingCarsCubit>();
          final isPermissionError = state.isPermissionError;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(22.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: (isPermissionError
                        ? WaitingCarsView.orange
                        : Colors.red)
                        .withValues(alpha: 0.22),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.035),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPermissionError
                          ? Icons.lock_outline_rounded
                          : Icons.error_outline_rounded,
                      color: isPermissionError
                          ? WaitingCarsView.orange
                          : Colors.red,
                      size: 48.sp,
                    ),
                    SizedBox(height: 15.h),
                    Text(
                      isPermissionError
                          ? 'الإجراء ده مش من اختصاصك'
                          : 'تعذر تنفيذ العملية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        color: WaitingCarsView.primary,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      isPermissionError
                          ? 'حسابك لا يملك الصلاحية المطلوبة لتنفيذ هذا الإجراء. برجاء الرجوع لمسؤول النظام.'
                          : state.error!,
                      textAlign: TextAlign.center,
                      textDirection: Directionality.of(context),
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.sp,
                        color: Colors.grey.shade700,
                        height: 1.8,
                      ),
                    ),
                    SizedBox(height: 22.h),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              final navigator = Navigator.of(context);
                              if (navigator.canPop()) {
                                navigator.pop();
                              } else {
                                cubit.getWaitingCars();
                              }
                            },
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('رجوع'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: WaitingCarsView.primary,
                              side: const BorderSide(
                                color: WaitingCarsView.primary,
                              ),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              textStyle: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: cubit.getWaitingCars,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('إعادة تحميل'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: WaitingCarsView.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              elevation: 0,
                              textStyle: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (state.filteredCars.isEmpty) {
          return RefreshIndicator(
            onRefresh: () =>
                context.read<WaitingCarsCubit>().getWaitingCars(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 100.h),
                Icon(
                  Icons.inbox_outlined,
                  size: 65.sp,
                  color: Colors.grey.shade400,
                ),
                SizedBox(height: 12.h),
                Center(
                  child: Text(
                    state.cars.isEmpty
                        ? 'لا توجد سيارات في الانتظار حالياً'
                        : 'لا توجد نتائج للبحث',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () =>
              context.read<WaitingCarsCubit>().getWaitingCars(),
          color: WaitingCarsView.primary,
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 20.h),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.filteredCars.length,
            itemBuilder: (context, index) {
              return _carCard(
                state,
                state.filteredCars[index],
              );
            },
          ),
        );
      },
    );
  }

  Widget _carCard(
      WaitingCarsState state,
      Map<String, dynamic> car,
      ) {
    final carId = (car['id'] as num).toInt();
    final items = state.itemsByCarId[carId] ?? [];
    final isProcessing = state.processingCars.contains(carId);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: WaitingCarsView.orange.withValues(alpha: 0.20),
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
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: WaitingCarsView.gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.business_outlined,
                        color: WaitingCarsView.primary,
                        size: 23.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            valueOf(car['company_name']),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: WaitingCarsView.primary,
                            ),
                          ),
                          Text(
                            'رقم الأوردر: ${valueOf(car['order_number'])}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: WaitingCarsView.orange.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                      child: Text(
                        'انتظار',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: WaitingCarsView.orange,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 13.h),
                Divider(color: Colors.grey.shade200),
                SizedBox(height: 12.h),

                if (items.isNotEmpty) ...[
                  Text(
                    'ملخص الأصناف',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: WaitingCarsView.primary,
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
                          color: WaitingCarsView.gold.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            valueOf(item['product_name']),
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: WaitingCarsView.primary,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.inventory_2_outlined,
                                  title: 'عدد البالتات',
                                  value: valueOf(item['quantity']),
                                ),
                              ),
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.water_drop_outlined,
                                  title: 'الحجم',
                                  value: '${valueOf(item['quality_ml'])} مل',
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.science_outlined,
                                  title: 'زجاجة / عبوة',
                                  value: valueOf(item['bottles_per_package']),
                                ),
                              ),
                              Expanded(
                                child: _infoItem(
                                  icon: Icons.water_drop,
                                  title: 'إجمالي الزجاجات',
                                  value: totalBottles(item),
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
                          value: valueOf(car['pallet_count']),
                        ),
                      ),
                      Expanded(
                        child: _infoItem(
                          icon: Icons.water_drop_outlined,
                          title: 'الكمية',
                          value: '${valueOf(car['quantity_ml'])} مل',
                        ),
                      ),
                    ],
                  ),
                ],

                SizedBox(height: 14.h),
                _detailRow(
                  icon: Icons.location_on_outlined,
                  title: 'العنوان',
                  value: valueOf(car['address']),
                ),
                SizedBox(height: 9.h),
                _detailRow(
                  icon: Icons.calendar_month_outlined,
                  title: 'تاريخ التسجيل الأصلي',
                  value: formatDate(car['created_at']),
                ),
                SizedBox(height: 9.h),
                _detailRow(
                  icon: Icons.access_time,
                  title: 'تاريخ التحويل للانتظار',
                  value: formatDate(car['moved_at']),
                ),

                if (car['notes'] != null &&
                    car['notes'].toString().trim().isNotEmpty) ...[
                  SizedBox(height: 14.h),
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
                              color: WaitingCarsView.primary,
                              size: 18.sp,
                            ),
                            SizedBox(width: 7.w),
                            Text(
                              'تعليمات وملاحظات',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: WaitingCarsView.primary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          car['notes'].toString(),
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
              ],
            ),
          ),

          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: const Color(0xffFAF9F7),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(18.r),
              ),
            ),
            child: Column(
              children: [
                if (isProcessing) ...[
                  const LinearProgressIndicator(
                    color: WaitingCarsView.primary,
                    minHeight: 3,
                  ),
                  SizedBox(height: 10.h),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        title: 'تم التحميل',
                        icon: Icons.check_circle_outline,
                        color: WaitingCarsView.green,
                        isLoading: isProcessing,
                        onTap: () {
                          confirmAction(
                            carId: carId,
                            title: 'تأكيد تحميل السيارة',
                            message: 'هل تؤكد نقل السيارة إلى سجلات التحميل؟',
                            functionName: 'move_waiting_car_to_new_storage',
                            successMessage: 'تم نقل السيارة إلى سجلات التحميل بنجاح',
                            actionColor: WaitingCarsView.green,
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: _actionButton(
                        title: 'إرجاع لليوم',
                        icon: Icons.undo_rounded,
                        color: WaitingCarsView.primary,
                        isLoading: isProcessing,
                        onTap: () {
                          confirmAction(
                            carId: carId,
                            title: 'إرجاع السيارة لسيارات اليوم',
                            message:
                            'سيتم إرجاع السيارة إلى قائمة سيارات اليوم بنفس رقم الأوردر وتاريخ التسجيل الأصلي. هل تريد المتابعة؟',
                            functionName: 'return_waiting_car_to_car',
                            successMessage:
                            'تم إرجاع السيارة إلى سيارات اليوم بنفس رقم الأوردر والتاريخ',
                            actionColor: WaitingCarsView.primary,
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: _actionButton(
                        title: 'حذف نهائي',
                        icon: Icons.delete_outline,
                        color: Colors.red,
                        isLoading: isProcessing,
                        onTap: () {
                          confirmAction(
                            carId: carId,
                            title: 'حذف السيارة نهائيًا',
                            message:
                            'هل أنت متأكد؟ سيتم حذف السيارة نهائيًا وإرجاع رصيد الزجاجات إلى المخزون؟',
                            functionName: 'delete_waiting_car',
                            successMessage:
                            'تم حذف السيارة وإرجاع رصيد الزجاجات إلى المخزون',
                            actionColor: Colors.red,
                          );
                        },
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: WaitingCarsView.gold,
          size: 20.sp,
        ),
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
                  color: WaitingCarsView.primary,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: WaitingCarsView.gold,
          size: 18.sp,
        ),
        SizedBox(width: 8.w),
        Text(
          '$title: ',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
            color: WaitingCarsView.primary,
          ),
        ),
        Expanded(
          child: Text(
            value,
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

  Widget _actionButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 48.h),
          padding: EdgeInsets.symmetric(
            horizontal: 3.w,
            vertical: 9.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: color.withValues(alpha: 0.30),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: 19.sp,
              ),
              SizedBox(height: 3.h),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
