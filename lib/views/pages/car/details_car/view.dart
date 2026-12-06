
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_divider.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/components/app_back.dart';
import '../../../../core/components/app_image.dart';
import '../../../../core/components/app_light_dark.dart';

import '../car/model.dart';
import 'cubit.dart';
import 'model.dart';
import 'state.dart';

class ProductDetailsCarView extends StatelessWidget {
  final CarModel car;

  const ProductDetailsCarView({
    super.key,
    required this.car,
  });

  String get formattedDate {
    final date = car.createdAt.toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetailsCarCubit()..getData(car.id),
      child: Scaffold(
        appBar: AppBar(
          actions: [AppLightDark()],
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: AppBack(
              pass: 'arrow-left.svg',
              onTap: () {
                goTo(HomePage(initialIndex: 2));
              },
            ),
          ),
          title: Text(
            'تفاصيل الشحنه',
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontFamily: 'Cairo',
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    AppContainerPar(),

                    SizedBox(height: 10.h),

                    AppImage(path: 'logo_product.jpg'),

                    SizedBox(height: 20.h),

                    Center(
                      child: Text(
                        car.companyName,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontFamily: 'Cairo',
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // رقم السيارة وعدد البالات
                    Row(
                      children: [
                        Expanded(
                          child: _infoCard(
                            context,
                            icon: 'car_car.png',
                            title: 'رقم السيارة',
                            value: 'عربية #${car.orderNumber}',
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: _infoCard(
                            context,
                            icon: 'millimeter.png',
                            title: 'عدد البالات',
                            value: '${car.palletCount} بالة',
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),

                    // الحجم والتاريخ
                    Row(
                      children: [
                        Expanded(
                          child: _infoCard(
                            context,
                            icon: 'millimeter.png',
                            title: 'الحجم',
                            value: '${car.quantityMl} مل',
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: _infoCard(
                            context,
                            icon: 'data_time.png',
                            title: 'التاريخ',
                            value: formattedDate,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),

                    AppDivider(),

                    SizedBox(height: 10.h),

                    Text(
                      'معلومات التوصيل',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontFamily: 'Cairo',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    SizedBox(height: 5.h),

                    // العنوان
                    Container(
                      constraints: BoxConstraints(minHeight: 85.h),
                      width: double.infinity,
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xffFFF8E1),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        children: [
                          AppImage(
                            path: 'Location.png',
                            height: 30.h,
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: Text(
                              car.address.isEmpty
                                  ? 'لا يوجد عنوان مسجل'
                                  : car.address,
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontFamily: 'Cairo',
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 5.h),

                    // الملاحظات
                    Container(
                      constraints: BoxConstraints(minHeight: 85.h),
                      width: double.infinity,
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xffFFF8E1),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Row(
                        children: [
                          AppImage(
                            path: 'time.png',
                            height: 30.h,
                          ),
                          SizedBox(width: 15.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'تعليمات خاصة',
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontFamily: 'Cairo',
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  car.notes.isEmpty
                                      ? 'لا توجد تعليمات'
                                      : car.notes,
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontFamily: 'Cairo',
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 5.h),

                    AppDivider(),

                    SizedBox(height: 5.h),

                    Text(
                      'محتويات الشحنه',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontFamily: 'Cairo',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // الأصناف المحملة في السيارة
                    BlocBuilder<DetailsCarCubit, DetailsCarState>(
                      builder: (context, state) {
                        if (state is DetailsCarLoadingState) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (state is DetailsCarErrorState) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(15.w),
                              child: Text(
                                'حدث خطأ أثناء تحميل الأصناف:\n${state.error}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontFamily: 'Cairo',
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          );
                        }

                        if (state is DetailsCarSuccessState) {
                          if (state.items.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.w),
                                child: Text(
                                  'لا توجد أصناف مسجلة في هذه الشحنة',
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontFamily: 'Cairo',
                                    fontSize: 15.sp,
                                  ),
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            itemCount: state.items.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final DetailsCarModel item =
                              state.items[index];

                              return Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Container(
                                  constraints:
                                  BoxConstraints(minHeight: 110.h),
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffFFF8E1),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Row(
                                    children: [
                                      AppImage(
                                        path: 'bottle.png',
                                        height: 35.h,
                                      ),

                                      SizedBox(width: 15.w),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              item.productName,
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontFamily: 'Cairo',
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),

                                            SizedBox(height: 5.h),

                                            Text(
                                              '${item.quantity} عبوة',
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),

                                            Text(
                                              'الحجم: ${item.qualityMl} مل',
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),

                                            Text(
                                              'إجمالي الزجاجات: ${item.totalBottles}',
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),

                                            Text(
                                              'عدد الزجاجات بالعبوة: ${item.bottlesPerPackage}',
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }

                        return const SizedBox();
                      },
                    ),

                    SizedBox(height: 15.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
      BuildContext context, {
        required String icon,
        required String title,
        required String value,
      }) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.40),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          SizedBox(width: 12.w),
          AppImage(
            path: icon,
            height: 20.h,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontFamily: 'Cairo',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
    );
  }
}
