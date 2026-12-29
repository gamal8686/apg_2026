import 'package:company_apg_2026/core/logic/shared_preferences.dart';
import 'package:company_apg_2026/splash.dart';
import 'package:company_apg_2026/views/pages/car/add_car/view.dart';
import 'package:company_apg_2026/views/pages/car/car/view.dart';
import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/view.dart';
import 'package:company_apg_2026/views/pages/employers/add/view.dart';
import 'package:company_apg_2026/views/pages/employers/edite/view.dart';
import 'package:company_apg_2026/views/pages/employers/employer/view.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:company_apg_2026/views/pages/order/add_order/view.dart';
import 'package:company_apg_2026/views/pages/order/order/view.dart';
import 'package:company_apg_2026/views/pages/order/order_details/view.dart';
import 'package:company_apg_2026/views/pages/products/add_products/view.dart';
import 'package:company_apg_2026/views/pages/products/items_management/view.dart';
import 'package:company_apg_2026/views/pages/products/product/view.dart';
import 'package:company_apg_2026/views/pages/products/product_location/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/components/app_them_project/cubit_theme.dart';
import 'core/components/app_them_project/get_theme_data_dark.dart';
import 'core/components/app_them_project/get_theme_data_light.dart';
import 'core/components/app_them_project/state_theme.dart';
import 'core/logic/helper_methods.dart';
import 'core/service/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eksdncdxluuukcrbzkdd.supabase.co',
    anonKey: 'sb_publishable_l3g9xl2Ddx1EYOmLotDX6A_IMIlXOkx',
  );
  initGetIt();

  await CashHelper.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Color(0xff5A3A22);

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return BlocProvider(
          create: (context) => CubitTheme(),
          child: BlocBuilder<CubitTheme, StateTheme>(
            builder: (context, state) => MaterialApp(
              navigatorKey: navKey,
              debugShowCheckedModeBanner: false,
              title: 'APG',
              theme: getThemeDataLight,
              darkTheme: getThemeDataDark,
              themeMode: CubitTheme.get(context).getTheme(),
              themeAnimationCurve: Curves.easeInOut,
              themeAnimationDuration: Duration(milliseconds: 700),
              builder: (context, child) => Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              ),
              home:SplashView (),
            ),
          ),
        );
      },
    );
  }
}
