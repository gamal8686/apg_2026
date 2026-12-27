
import 'package:company_apg_2026/views/pages/home_page/cubit.dart';
import 'package:company_apg_2026/views/pages/home_page/home_nav_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/components/app_image.dart';

class HomePage extends StatelessWidget {
  final int initialIndex;

  const HomePage({
    super.key,
    this.initialIndex = 0,
  });

  static const Color primary = Color(0xff80634F);
  static const Color gold = Color(0xffC49A55);
  static const Color background = Color(0xffFCFAF7);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => HomepageCubit(
            initialIndex: initialIndex,
          ),
        ),
        BlocProvider(
          create: (_) => HomeNavCubit(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final cubit = context.watch<HomepageCubit>();

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
            },
            child: Scaffold(
              extendBody: true,
              backgroundColor: primary,
              body: Container(
                color: background,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(cubit.currentIndex),
                    child: cubit.list[cubit.currentIndex].page,
                  ),
                ),
              ),
              bottomNavigationBar: _bottomNavigationBar(
                context,
                cubit,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _bottomNavigationBar(
      BuildContext context,
      HomepageCubit cubit,
      ) {
    return Container(
      decoration: const BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
        bottom: 5.h,
        top: 5.h,
      ),
      child: BlocBuilder<HomeNavCubit, int>(
        builder: (context, state) {
          final navCubit = context.read<HomeNavCubit>();

          final allItems = [
            const _NavItem(
              pageIndex: 0,
              image: 'category.png',
              label: 'الرئيسية',
              count: 0,
            ),
            const _NavItem(
              pageIndex: 1,
              image: 'product_home.png',
              label: 'الإنتاج',
              count: 0,
            ),
            _NavItem(
              pageIndex: 2,
              image: 'car.png',
              label: 'الشحن',
              count: navCubit.carsTodayCount,
            ),
            const _NavItem(
              pageIndex: 3,
              image: 'parson.png',
              label: 'الموظفين',
              count: 0,
            ),
            _NavItem(
              pageIndex: 4,
              image: 'orders.png',
              label: 'التعليمات',
              count: navCubit.ordersCount,
            ),
            const _NavItem(
              pageIndex: 5,
              image: 'orders.png',
              label: 'إرسال تعليمات',
              count: 0,
            ),
          ];

          // إظهار الصفحات المسموح بها فقط.
          final items = allItems
              .where((item) => cubit.canOpenPage(item.pageIndex))
              .toList();

          return Container(
            padding: EdgeInsets.only(
              top: 10.h,
              bottom: 8.h,
            ),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.22),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              bottom: true,
              child: Row(
                children: List.generate(
                  items.length,
                      (index) {
                    final item = items[index];

                    // المقارنة برقم الصفحة الأصلي وليس ترتيب العنصر الظاهر.
                    final selected =
                        cubit.currentIndex == item.pageIndex;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (cubit.currentIndex != item.pageIndex) {
                            cubit.changeIndex(item.pageIndex);
                          }

                          navCubit.loadCounts();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          margin: EdgeInsets.symmetric(
                            horizontal: 3.w,
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: 7.h,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.white.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: selected ? 1.13 : 1,
                                    duration: const Duration(
                                      milliseconds: 250,
                                    ),
                                    child: AppImage(
                                      path: item.image,
                                      height: 23.h,
                                    ),
                                  ),
                                  if (item.count > 0)
                                    Positioned(
                                      top: -10.h,
                                      right: -12.w,
                                      child: AnimatedScale(
                                        scale: selected ? 1.1 : 1,
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        child: Container(
                                          constraints: BoxConstraints(
                                            minWidth: 17.w,
                                            minHeight: 17.h,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 4.w,
                                            vertical: 1.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: gold,
                                            borderRadius:
                                            BorderRadius.circular(20.r),
                                            border: Border.all(
                                              color: primary,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            item.count > 99
                                                ? '99+'
                                                : '${item.count}',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.w900,
                                              fontFamily: 'Cairo',
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 5.h),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(
                                  milliseconds: 250,
                                ),
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: selected ? 11.sp : 9.sp,
                                  fontWeight: selected
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.65),
                                ),
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.visible,
                                  softWrap: false,
                                ),
                              ),
                              SizedBox(height: 5.h),
                              AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 300,
                                ),
                                width: selected ? 20.w : 0,
                                height: 3.h,
                                decoration: BoxDecoration(
                                  color: gold,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavItem {
  final int pageIndex;
  final String image;
  final String label;
  final int count;

  const _NavItem({
    required this.pageIndex,
    required this.image,
    required this.label,
    required this.count,
  });
}
