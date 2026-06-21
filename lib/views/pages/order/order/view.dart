import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_container_par.dart';
import 'package:company_apg_2026/core/components/app_divider.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/views/pages/order/order/cubit.dart';
import 'package:company_apg_2026/views/pages/order/order/state.dart';
import 'package:company_apg_2026/views/pages/order/order_details/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../order/order/model.dart';

import '../../../../core/components/app_back.dart';
import '../../../../core/components/app_light_dark.dart';
import '../../../../core/components/app_search.dart';
import '../../../../core/logic/admin.dart';
import '../add_order/view.dart';
import 'cubit.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderCubit(),
      child: Builder(
        builder: (context) {
          final cubit = BlocProvider.of<OrderCubit>(context);
          return Scaffold(
            appBar: AppBar(
              actions: [AppLightDark()],

              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child:
                    //todo
                    // Admin.isAdmin?
                    AppBack(
                      pass: 'plus.svg',
                      onTap: () {
                        goTo(AddOrderView());
                      },
                    ),

                //:null,
              ),
              title: Text(
                'اداره التعليمات',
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
                    'التعليمات  والتحديثات',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'تابع اخر التعليمات والتنبيهات الخاصه بالعمل',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    height: 50.h,
                    child: BlocBuilder<OrderCubit, OrderState>(
                      builder: (context, state) {
                        final cubit = context.read<OrderCubit>();
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: BouncingScrollPhysics(),
                          itemCount: cubit.shifts.length,
                          itemBuilder: (context, index) {
                            bool isSelected = index == cubit.selectedIndex;

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  cubit.changeIndex(index);
                                },
                                child: AnimatedScale(
                                  duration: Duration(milliseconds: 300),
                                  scale: isSelected ? 1.1 : .9,
                                  child: AnimatedContainer(
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,

                                    width: 90.w,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(context).primaryColor
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 15,
                                                offset: Offset(0, 4),
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: Duration(milliseconds: 300),
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : Theme.of(context).primaryColor,
                                          fontSize: isSelected ? 20.sp : 17.sp,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Cairo',
                                        ),
                                        child: Text(cubit.shifts[index].name),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 5.h),
                  AppDivider(),
                  SizedBox(height: 5.h),
                  Expanded(
                    child: BlocBuilder<OrderCubit, OrderState>(
                      builder: (context, state) {
                        final cubit = context.read<OrderCubit>();
                        return ListView.builder(
                          itemCount: cubit.orders.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: Color(0xffc2c7cc)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).primaryColor,
                                      blurRadius: 0,
                                      spreadRadius: 1,
                                      offset: Offset(5, 0),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 14.w,
                                              vertical: 6.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                            ),
                                            child: Text(
                                              'عاجل',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontFamily: 'Cairo',
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),

                                          SizedBox(width: 10.w),

                                          Text(
                                            'إشعار رسمي',
                                            style: TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                            ),
                                          ),

                                          Spacer(),

                                          Container(
                                            height: 10.h,
                                            width: 10.w,
                                            decoration: BoxDecoration(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10.h),
                                      Text(
                                        cubit.orders[index].text,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 25.sp,
                                          color: Theme.of(context).primaryColor,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      Text(
                                        cubit.orders[index].title,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Theme.of(context).primaryColor,
                                          fontFamily: 'Cairo',
                                          fontSize: 20.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 5.h),
                                      Row(
                                        children: [
                                          AppImage(
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                            path: 'time.png',
                                            height: 20.h,
                                            width: 20.w,
                                          ),
                                          SizedBox(width: 10.w),
                                          Text(
                                            cubit.orders[index].createdAt
                                                .toString(),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
                                              fontFamily: 'Cairo',
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          SizedBox(width: 10.w),

                                          // Row(
                                          //   children: [
                                          //     Expanded(
                                          //       child: GestureDetector(
                                          //         onTap: () {
                                          //           goTo(OrderDetails());
                                          //         },
                                          //         child: Container(
                                          //           height: 40.h,
                                          //           width: 90.w,
                                          //           decoration: BoxDecoration(
                                          //             color: Theme.of(
                                          //               context,
                                          //             ).primaryColor,
                                          //             borderRadius:
                                          //                 BorderRadius.circular(
                                          //                   25.r,
                                          //                 ),
                                          //           ),
                                          //           child: Center(
                                          //             child: Text(
                                          //               'تفاصيل',
                                          //               style: TextStyle(
                                          //                 color: Colors.white,
                                          //                 fontFamily: 'Cairo',
                                          //                 fontSize: 18.sp,
                                          //                 fontWeight:
                                          //                     FontWeight.w700,
                                          //               ),
                                          //             ),
                                          //           ),
                                          //         ),
                                          //       ),
                                          //     ),
                                          //
                                          //     Spacer(),
                                          //     //todo
                                          //     // if(Admin.isAdmin)
                                          //     GestureDetector(
                                          //       onTap: () {},
                                          //       child: CircleAvatar(
                                          //         radius: 30.r,
                                          //         backgroundColor: Theme.of(
                                          //           context,
                                          //         ).primaryColor,
                                          //         child: AppImage(
                                          //           path: 'delete_order.png',
                                          //
                                          //           width: 25.w,
                                          //           color: Colors.white,
                                          //         ),
                                          //       ),
                                          //     ),
                                          //   ],
                                          // ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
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
}
