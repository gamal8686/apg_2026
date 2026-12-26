
import 'package:company_apg_2026/core/components/app_button.dart';
import 'package:company_apg_2026/core/components/app_image.dart';
import 'package:company_apg_2026/core/components/app_input.dart';
import 'package:company_apg_2026/core/components/app_login_or_register.dart';
import 'package:company_apg_2026/core/logic/shared_preferences.dart';
import 'package:company_apg_2026/views/auth/login/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/components/app_validator.dart';
import '../../../core/logic/helper_methods.dart';
import '../../../core/service/service_locator.dart';
import '../../pages/employers/add/view.dart';
import '../../pages/home_page/view.dart';
import '../../pages/doctor/doctor_view/view.dart';
import '../Create_Login/cubit.dart';
import '../create_login/view.dart';
import 'cubit.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<LoginCubit>();

          return PopScope(
            canPop: false,
            child: Scaffold(
              backgroundColor: Color(0xffE4E4E4),
              body: SingleChildScrollView(
                padding: EdgeInsetsGeometry.all(15.w),
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    children: [
                      SizedBox(height: 50.h),
                      ClipOval(
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: AppImage(
                          fit: BoxFit.cover,
                          path: 'log.png',
                          height: 100.h,
                          width: 120.w,
                        ),
                      ),
                      Text(
                        'تسجيل الدخول',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'لتسجيل الدخول إلى حسابك في التطبيق، أدخل بريدك\nالإلكتروني وكلمة المرور.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 24.h),
                      AppInput(
                        controller: cubit.email,
                        validator: InputValidator.phoneValidator,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: AppImage(
                            path: 'email.png',
                            height: 24.h,
                            width: 24.w,
                          ),
                        ),
                        label: 'بريد إلكتروني',
                      ),
                      AppInput(
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: AppImage(
                            path: 'password.png',
                            height: 24.h,
                            width: 24.w,
                          ),
                        ),
                        controller: cubit.password,
                        validator: InputValidator.passwordValidator,
                        isKeyboardType: true,
                        isPassword: true,
                        label: 'كلمة المرور',
                      ),
                      Row(
                        children: [
                          Checkbox(
                            onChanged: (value) {},
                            value: true,
                          ),
                          Spacer(),
                          Text(
                            'هل نسيت كلمة المرور؟',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w500,
                              color: Color(0xff4E4E4E),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15.h),
                      BlocConsumer<LoginCubit, StateLogin>(
                        listener: (context, state) async {
                          if (state is StateLoginSuccess) {
                            try {
                              final supabase =
                                  Supabase.instance.client;
                              final userId =
                                  supabase.auth.currentUser!.id;

                              CashHelper.setIsNotFirst();

                              // التحقق من حساب الدكتور
                              final doctor = await supabase
                                  .from('doctor')
                                  .select('id')
                                  .eq('user_id', userId)
                                  .maybeSingle();

                              if (!context.mounted) return;

                              if (doctor != null) {
                                goTo(DoctorView());
                                return;
                              }

                              // التحقق من حساب الأدمن الرئيسي
                              final admin = await supabase
                                  .from('system_admins')
                                  .select('user_id')
                                  .eq('user_id', userId)
                                  .maybeSingle();

                              if (!context.mounted) return;

                              if (admin != null) {
                                goTo(HomePage(initialIndex: 0));
                                return;
                              }

                              // التحقق من حساب الموظف واكتمال بياناته
                              // التحقق من حساب الموظف
                              final employee = await supabase
                                  .from('employees')
                                  .select('employee_number')
                                  .eq('user_id', userId)
                                  .maybeSingle();

                              if (!context.mounted) return;

                              if (employee == null ||
                                  (employee['employee_number'] ?? '').toString().trim().isEmpty) {
                                goTo(AddEmployerView());
                              } else {
                                goTo(HomePage(initialIndex: 0));
                              }

                              // لو مفيش سجل موظف
                              if (employee == null) {
                                goTo(AddEmployerView());
                                return;
                              }

                              // التحقق من اكتمال البيانات المطلوبة
                              final isEmployeeComplete =
                                  (employee['employee_number'] ?? '')
                                      .toString()
                                      .trim()
                                      .isNotEmpty &&
                                      (employee['name'] ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      (employee['phone'] ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      (employee['address'] ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      (employee['job_title'] ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      (employee['national_id'] ?? '')
                                          .toString()
                                          .trim()
                                          .isNotEmpty &&
                                      employee['department_id'] != null &&
                                      employee['shift_id'] != null;

                              if (isEmployeeComplete) {
                                goTo(HomePage(initialIndex: 0));
                              } else {
                                goTo(AddEmployerView());
                              }
                            } catch (e) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'حدث خطأ أثناء تحديد نوع الحساب: $e',
                                  ),
                                ),
                              );
                            }
                          }

                          if (state is StateLoginError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.error),
                              ),
                            );
                          }
                        },
                        builder: (context, state) {
                          if (state is StateLoginLoading) {
                            return Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          return AppButton(
                            text: 'تسجيل الدخول',
                            width: double.infinity,
                            onPressed: () {
                              if (cubit.formKey.currentState!.validate()) {
                                cubit.sentData();
                              }
                            },
                          );
                        },
                      ),
                      SizedBox(height: 15.h),
                      AppLoginOrRegister(
                        onPressed: () {
                          goTo(CreateLoginView());
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
