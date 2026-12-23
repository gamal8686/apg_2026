
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/logic/helper_methods.dart';
import 'package:company_apg_2026/core/logic/shared_preferences.dart';
import 'package:company_apg_2026/views/auth/login/view.dart';
import 'package:company_apg_2026/views/pages/home_page/view.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/view.dart';
import 'package:company_apg_2026/views/pages/employers/add/view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'on_boarding.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    Widget startPage;

    // أول مرة يفتح التطبيق
    if (CashHelper.getIsNotFirst) {
      startPage = OnBoardingView();
    } else {
      final supabase = Supabase.instance.client;
      final session = supabase.auth.currentSession;

      // لا توجد جلسة تسجيل دخول محفوظة
      if (session == null) {
        startPage = LoginView();
      } else {
        try {
          final userId = session.user.id;

          // تحديث بيانات الحساب المحفوظة على الموبايل
          await CashHelper.saveLoginData(userId: userId);

          // التحقق من حساب الدكتور
          final doctor = await supabase
              .from('doctor')
              .select('id')
              .eq('user_id', userId)
              .maybeSingle();

          if (doctor != null) {
            startPage = DoctorView();
          } else {
            // التحقق من الأدمن الرئيسي
            final admin = await supabase
                .from('system_admins')
                .select('user_id')
                .eq('user_id', userId)
                .maybeSingle();

            if (admin != null) {
              startPage = HomePage(initialIndex: 0);
            } else {
              // التحقق من الموظف
              final employee = await supabase
                  .from('employees')
                  .select('id')
                  .eq('user_id', userId)
                  .maybeSingle();

              if (employee != null) {
                startPage = HomePage(initialIndex: 0);
              } else {
                startPage = AddEmployerView();
              }
            }
          }
        } catch (e) {
          // في حالة وجود مشكلة في الاتصال أو قراءة البيانات
          startPage = LoginView();
        }
      }
    }

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    goTo(startPage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: AppImage(
        path: 'my_name.png',
        height: 60.h,
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: AppImage(
          path: 'splash.jpg',
          height: 250.h,
        ),
      ),
    );
  }
}
