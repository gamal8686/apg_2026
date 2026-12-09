
import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import '../../../../core/logic/helper_methods.dart';
import '../../car/car/view.dart';
import '../../car/loading_history/view.dart';
import '../../car/waiting_cars/view.dart';
import '../../employers/employer/view.dart';

class DoctorCubit extends Cubit<DoctorState> {
  DoctorCubit() : super(DoctorInitialState());
  final SupabaseClient client = Supabase.instance.client;

  RealtimeChannel? _doctorChannel;
  Timer? _refreshTimer;
  void subscribeToDoctorUpdates() {
    _doctorChannel = client.channel('doctor-dashboard-updates');

    void refreshDashboard(PostgresChangePayload payload) {
      _refreshTimer?.cancel();

      _refreshTimer = Timer(
        const Duration(milliseconds: 300),
            () {
          if (!isClosed) {
            getDoctorData(showLoading: false);
          }
        },
      );
    }

    _doctorChannel!
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'car',
      callback: refreshDashboard,
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'waiting_cars',
      callback: refreshDashboard,
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'employees',
      callback: refreshDashboard,
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'salary_details',
      callback: refreshDashboard,
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'doctor',
      callback: refreshDashboard,
    )
        .subscribe();
  }

  @override
  Future<void> close() async {
    _refreshTimer?.cancel();

    if (_doctorChannel != null) {
      await client.removeChannel(_doctorChannel!);
    }

    await super.close();
  }
  // ================= PRESIDENT DATA =================

  Map<String, dynamic> doctorData = {};

  String doctorName = '';
  String doctorImage = '';
  String doctorJobTitle = '';

  double doctorSalary = 0;

  // ================= EMPLOYEES DATA =================

  List<Map<String, dynamic>> allEmployees = [];

  String totalEmployeesSalary = '0';

  // ================= GET PRESIDENT DATA =================

  Future<void> getPresidentData() async {
    final response = await Supabase.instance.client
        .from('doctor')
        .select('name, image_url, job_title, salary')
        .eq('id', 1)
        .single();

    doctorData = response;

    doctorName = response['name']?.toString() ?? '';

    doctorImage = response['image_url']?.toString() ?? '';

    doctorJobTitle = response['job_title']?.toString() ?? '';

    doctorSalary = double.tryParse(
      response['salary']?.toString() ?? '0',
    ) ??
        0;
  }

  // ================= GET DASHBOARD DATA =================

  Future<void> getDoctorData({bool showLoading = true}) async {
    try {
      if (showLoading) {
        emit(DoctorLoadingState());
      }

      final client = Supabase.instance.client;

      // Get employees count
      final employees = await client
          .from('employees')
          .select('id');

      // Get employees salaries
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

      // Employees count
      departments[0]['subtitle_2'] = employees.length.toString();

      // Total employees salaries
      final roundedSalary = total.round();

      totalEmployeesSalary = roundedSalary.toString();

      departments[1]['subtitle_2'] = '\$$roundedSalary';

      // ================= CARS DATA =================

      // تحديد يوم التشغيل من الساعة 8 صباحاً إلى 8 صباحاً
      final now = DateTime.now();

      DateTime start = DateTime(
        now.year,
        now.month,
        now.day,
        8,
      );

      if (now.isBefore(start)) {
        start = start.subtract(const Duration(days: 1));
      }

      final end = start.add(const Duration(days: 1));

      final startUtc = start.toUtc().toIso8601String();
      final endUtc = end.toUtc().toIso8601String();

      print('========== DOCTOR CARS DATA ==========');
      print('START LOCAL: $start');
      print('END LOCAL: $end');
      print('START UTC: $startUtc');
      print('END UTC: $endUtc');

      // سيارات اليوم
      final todayCars = await client
          .from('car')
          .select('id')
          .gte('created_at', startUtc)
          .lt('created_at', endUtc);

      // السيارات المؤجلة
      final waitingCars = await client
          .from('waiting_cars')
          .select('id');


      // القراءة من new_storage حسب وقت التحميل الفعلي loaded_at
      final loadedCars = await client
          .from('new_storage')
          .select('id, loaded_at')
          .gte('loaded_at', startUtc)
          .lt('loaded_at', endUtc);

      // وضع الأرقام في الأقسام
      departments[2]['subtitle_2'] = todayCars.length.toString();

      departments[3]['subtitle_2'] = waitingCars.length.toString();

      departments[4]['subtitle_2'] = loadedCars.length.toString();

      print('DOCTOR TODAY CARS: ${todayCars.length}');
      print('DOCTOR WAITING CARS: ${waitingCars.length}');
      print('DOCTOR LOADED CARS: ${loadedCars.length}');
      print('DOCTOR LOADED RECORDS: $loadedCars');
      print('========== DOCTOR CARS DATA SUCCESS ==========');

      // Get president data
      await getPresidentData();

      emit(DoctorSuccessState());
    } catch (e, stackTrace) {
      print('========== DOCTOR DATA ERROR ==========');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');

      emit(DoctorErrorState(e.toString()));
    }
  }

  // ================= DEPARTMENTS =================

  final List<Map<String, dynamic>> departments = [
    {
      'title': 'الموظفين',
      'subtitle': 'عدد الموظفين بالشركة',
      'subtitle_2': '',
      'icon': Icons.people_alt_rounded,
    },
    {
      'title': 'المرتبات',
      'subtitle': 'مرتبات للشهر الحالي',
      'subtitle_2': '0 جنيه',
      'icon': Icons.payments_rounded,
    },
    {
      'title': 'سيارات اليوم',
      'subtitle': 'متابعة السيارات المسجلة اليوم',
      'subtitle_2': '0',
      'icon': Icons.today_rounded,
    },
    {
      'title': 'السيارات المؤجلة',
      'subtitle': 'متابعة السيارات المؤجلة',
      'subtitle_2': '0',
      'icon': Icons.pending_actions_rounded,
    },
    {
      'title': 'السيارات المحملة',
      'subtitle': 'متابعة الشحنات التي تم تحميلها',
      'subtitle_2': '0',
      'icon': Icons.local_shipping_rounded,
    },
  ];

  // ================= SALARY DETAILS =================

  final List<Map<String, String>> salaryDetails = [
    {'title': 'الراتب الأساسي', 'value': '0 جنيه'},
    {'title': 'بدل انتقال', 'value': '0 جنيه'},
    {'title': 'الحوافز', 'value': '0 جنيه'},
    {'title': 'التأمينات', 'value': '0 جنيه'},
    {'title': 'الضرائب', 'value': '0 جنيه'},
    {'title': 'الغياب', 'value': '0 جنيه'},
  ];

  // ================= OPEN DEPARTMENT =================

  void openDepartment(String title) {
    switch (title) {
      case 'الموظفين':
        goTo(const EmployerView(fromDoctor: true));
        break;

      case 'المرتبات':
        goTo(const SalaryDoctorView());
        break;

      case 'سيارات اليوم':
        goTo(const CarView(fromDoctor: true));
        break;

      case 'السيارات المؤجلة':
        goTo(const WaitingCarsView());
        break;

      case 'السيارات المحملة':
        goTo(const LoadingHistoryView());
        break;

      case 'الإعدادات':
      // goTo(const SettingsView());
        break;
    }
  }
}
