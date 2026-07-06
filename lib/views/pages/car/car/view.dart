import 'dart:core';

import 'package:company_apg_2026/core/components/app_back.dart';
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_light_dark.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/car/car/state.dart';
import 'package:company_apg_2026/views/pages/car/details_car/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/components/app_container_par.dart';
import '../add_car/view.dart';
import 'cubit.dart';

class CarView extends StatefulWidget {
  const CarView({super.key});

  @override
  State<CarView> createState() => _CarViewState();
}

class _CarViewState extends State<CarView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    _animation = Tween<Offset>(
      begin: Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarCubit(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child:
                    //todo
                    // Admin.isAdmin?
                    AppBack(
                      pass: 'plus.svg',
                      onTap: () {
                        goTo(AddCarView());
                      },
                    ),
                //:null,

                //:null,
              ),
              actions: [AppLightDark()],
              title: Text(
                ' اداره عربيات التحميل',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppContainerPar(),

                  SizedBox(height: 10.h),
                  Text(
                    'جدول توزيع الادويه اليوم',
                    style: TextStyle(
                      color: Color(0xff263238),
                      fontFamily: 'Cairo',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  BlocBuilder<CarCubit, CarState>(
                    builder: (context, state) {
                      final cubitAnimation = context.read<CarCubit>();
                      return SlideTransition(
                        position: _animation,
                        child: FadeTransition(
                          opacity: _controller,
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xffFDF0E9),
                                    border: Border.all(
                                      color: const Color(0xffEFEFEF),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  height: 120.h,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppImage(
                                        path: 'car_car.png',
                                        height: 20.h,
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        '${cubitAnimation.car.length}',
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontFamily: 'Cairo',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        'عربيات اليوم',
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontFamily: 'Cairo',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xffFFF3E0),
                                    border: Border.all(
                                      color: const Color(0xffEFEFEF),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  height: 120.h,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AppImage(path: 'inbox.png', height: 20.h),
                                      SizedBox(height: 5.h),
                                      Text(
                                        '${cubitAnimation.car.length}',
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontFamily: 'Cairo',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        'عربيات اليوم',
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontFamily: 'Cairo',
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 10.h),
                  Expanded(
                    child: BlocBuilder<CarCubit, CarState>(
                      builder: (context, state) {
                        final cubit = context.read<CarCubit>();

                        if (state is CarLoadingState) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state is CarSuccessState) {
                          return ListView.builder(
                            itemCount: cubit.car.length,
                            itemBuilder: (context, index) {
                              final car = cubit.car[index];

                              return Column(
                                children: [
                                  Container(
                                    margin: EdgeInsets.only(bottom: 10.h),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffFDF0E9),
                                      border: Border.all(
                                        color: const Color(0xffEFEFEF),
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          car.companyName ?? '',
                                          style: TextStyle(
                                            color: const Color(0xff292D32),
                                            fontFamily: 'Cairo',
                                            fontSize: 25.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        SizedBox(height: 5.h),
                                        Row(
                                          children: [
                                            Text(
                                              car.companyName ?? '',

                                              style: TextStyle(
                                                color: const Color(0xff292D32),
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const Spacer(),
                                            Container(
                                              height: 35.h,
                                              width: 150,
                                              padding: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.rectangle,
                                                borderRadius: BorderRadius.circular(15),
                                                border: Border.all(
                                                  color: Colors.black,
                                                  width: 2,

                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '${car.orderNumber}',
                                                  style: TextStyle(
                                                    color: const Color(
                                                      0xff292D32,
                                                    ),
                                                    fontSize: 20.sp,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 10.h),

                                        Row(
                                          children: [
                                            AppImage(
                                              path: 'inbox_car.png',
                                              height: 30.h,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              "${car.palletCount}" ?? '',
                                              style: TextStyle(
                                                color: const Color(0xff292D32),
                                                fontFamily: 'Cairo',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            SizedBox(width: 5.w),
                                            const Text('بالتة'),
                                            SizedBox(width: 80.w),
                                            AppImage(
                                              path: 'millimeter.png',
                                              height: 30.h,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text('${car.quantityMl}'),
                                            const Text('مل'),
                                          ],
                                        ),

                                        SizedBox(height: 10.h),

                                        Row(
                                          children: [
                                            AppImage(
                                              path: 'Location.png',
                                              height: 30.h,
                                              width: 30,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(car.address ?? ''),
                                          ],
                                        ),

                                        SizedBox(height: 10.h),

                                        Row(
                                          children: [
                                            AppImage(
                                              path: 'time.png',
                                              height: 30.h,
                                              width: 30,
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              car.createdAt.toString() ?? '',
                                            ),
                                          ],
                                        ),

                                        SizedBox(height: 10.h),

                                        Text(
                                          'تعليمات خاصه :',
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            fontFamily: 'Cairo',
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),

                                        SizedBox(height: 10.h),

                                        Container(
                                          height: 85.h,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                            color: const Color(0xffeed6b0),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              car.notes ?? '',
                                              maxLines: 5,
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: 10.h),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                text: 'تفاصيل',
                                                onPressed: () {
                                                  goTo(ProductDetailsCarView());
                                                },
                                              ),
                                            ),
                                            SizedBox(width: 5.w),
                                            Expanded(
                                              child: AppButton(
                                                color: Colors.red,
                                                text: 'حذف',
                                                onPressed: () {
                                                  cubit.deleteCar(car.id);
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        }

                        return const SizedBox();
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
}
