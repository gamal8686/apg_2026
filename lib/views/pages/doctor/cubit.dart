import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/doctor/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/logic/helper_methods.dart';
import '../employers/employer/view.dart';
import 'state.dart';

class DoctorCubit extends Cubit<DoctorState> {
  DoctorCubit() : super(DoctorInitialState());


  List<Map<String, dynamic>> allEmployees = [];
  Future<void> getDoctorData() async {
    try {
      emit(DoctorLoadingState());

      final client = Supabase.instance.client;

      final employees = await client
          .from('employees')
          .select('id');

      final salaries = await client
          .from('salary_details')
          .select('total_salary');

      double total = 0;

      for (final item in salaries) {
        total += double.tryParse(
          item['total_salary']?.toString() ?? '0',
        ) ??
            0;
      }

      departments[0]['subtitle_2'] = employees.length.toString();

      final roundedSalary = total.round();

      doctorSalary = roundedSalary.toString();
      departments[1]['subtitle_2'] = '\$$roundedSalary';
      emit(DoctorSuccessState());
    } catch (e) {
      emit(DoctorErrorState(e.toString()));
    }
  }


  String doctorSalary = '0';



  final List<Map<String, dynamic>> departments = [
    {
      'title': 'الموظفين',
      'subtitle': 'عدد الموظفين بالشركة',
      'subtitle_2': '',
      'icon': Icons.people_alt_rounded,
    },
    {
      'title': 'المرتبات',
      'subtitle': 'مرتبات للشهر الحالى',
      'subtitle_2': '0 جنيه',
      'icon': Icons.payments_rounded,
    },
    {
      'title': 'السيارات',
      'subtitle': 'إدارة حركة السيارات',
      'subtitle_2': '500',
      'icon': Icons.local_shipping_rounded,
    },
    {
      'title': 'الطلبات',
      'subtitle': 'متابعة طلبات الشركة',
      'subtitle_2': '500',
      'icon': Icons.shopping_cart_rounded,
    },
    {
      'title': 'التقارير',
      'subtitle': 'تقارير وإحصائيات الشركة',
      'subtitle_2': '500',
      'icon': Icons.analytics_rounded,
    },
    {
      'title': 'الإعدادات',
      'subtitle': 'إعدادات النظام',
      'subtitle_2': '700',
      'icon': Icons.settings_rounded,
    },
  ];

  final List<Map<String, String>> salaryDetails = [
    {'title': 'الراتب الأساسي', 'value': '0 جنيه'},
    {'title': 'بدل انتقال', 'value': '0 جنيه'},
    {'title': 'الحوافز', 'value': '0 جنيه'},
    {'title': 'التأمينات', 'value': '0 جنيه'},
    {'title': 'الضرائب', 'value': '0 جنيه'},
    {'title': 'الغياب', 'value': '0 جنيه'},
  ];
  void openDepartment(String title) {
    switch (title) {
      case 'الموظفين':
        goTo(const EmployerView(fromDoctor: true));
        break;

      case 'المرتبات':
       goTo(const SalaryDoctorView());
        break;

      case 'السيارات':
       // goTo(const CarView());
        break;

      case 'الطلبات':
      //goTo(const OrdersView());
        break;

      case 'التقارير':
      // goTo(const ReportsView());
        break;

      case 'الإعدادات':
      // goTo(const SettingsView());
        break;
    }
  }
}