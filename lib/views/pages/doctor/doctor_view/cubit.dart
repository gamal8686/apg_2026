
import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/state.dart';
import 'package:company_apg_2026/core/services/storage_image.dart';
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
  DoctorCubit() : super(DoctorInitialState()) {
    subscribeToDoctorUpdates();
    getDoctorData();
  }

  final SupabaseClient client = Supabase.instance.client;

  RealtimeChannel? _doctorChannel;
  Timer? _refreshTimer;

  // ================= REALTIME =================

  void subscribeToDoctorUpdates() {
    _doctorChannel = client.channel('doctor-dashboard-updates');

    void refreshDashboard(PostgresChangePayload payload) {
      print('========== DOCTOR REALTIME EVENT ==========');
      print('TABLE: ${payload.table}');
      print('EVENT: ${payload.eventType}');

      _refreshTimer?.cancel();

      _refreshTimer = Timer(const Duration(milliseconds: 300), () {
        if (!isClosed) {
          print('DOCTOR DASHBOARD REFRESH STARTED');
          getDoctorData(showLoading: false);
        }
      });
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
      table: 'new_storage',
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
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'glass_products',
      callback: refreshDashboard,
    )
        .subscribe((status, error) {
      print('========== DOCTOR REALTIME STATUS ==========');
      print('STATUS: $status');
      print('ERROR: $error');
    });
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

  // ================= INVENTORY DATA =================

  double totalInventoryValue = 0;

  // ================= EMPLOYEES DATA =================

  List<Map<String, dynamic>> allEmployees = [];

  String totalEmployeesSalary = '0';

  // ================= GET PRESIDENT DATA =================

  Future<void> getPresidentData() async {
    final response = await client
        .from('doctor')
        .select('name, image_url, job_title, salary')
        .eq('id', 1)
        .single();

    doctorData = response;

    doctorName = response['name']?.toString() ?? '';

    doctorImage = await createStorageImageUrl(
      client: client,
      value: response['image_url']?.toString(),
      bucket: 'president-images',
    );

    doctorJobTitle = response['job_title']?.toString() ?? '';

    doctorSalary =
        double.tryParse(response['salary']?.toString() ?? '0') ?? 0;
  }

  // ================= GET INVENTORY VALUE =================

  Future<void> getInventoryValue() async {
    final products = await client
        .from('glass_products')
        .select('total_bottles_value');

    double total = 0;

    for (final item in products) {
      total +=
          double.tryParse(item['total_bottles_value']?.toString() ?? '0') ??
              0;
    }

    totalInventoryValue = total;
  }

  // ================= GET DASHBOARD DATA =================

  Future<void> getDoctorData({bool showLoading = true}) async {
    try {
      if (showLoading) {
        emit(DoctorLoadingState());
      }

      // ================= EMPLOYEES DATA =================

      final employees = await client.from('employees').select('id');

      // ================= TOTAL EMPLOYEES SALARY =================
      // الجمع يتم داخل Supabase من خلال الدالة المنشأة

      final salaryResponse =
      await client.rpc('get_total_employees_salary');

      final total =
          double.tryParse(salaryResponse.toString()) ?? 0;

      departments[0]['subtitle_2'] = employees.length.toString();

      final roundedSalary = total.round();

      totalEmployeesSalary = roundedSalary.toString();

      departments[1]['subtitle_2'] = '$roundedSalary جنيه';

      // ================= INVENTORY VALUE =================

      await getInventoryValue();

      // ================= CARS DATA =================

      // آخر 24 ساعة حسب توقيت الجهاز المحلي
      final now = DateTime.now();
      final start = now.subtract(const Duration(hours: 24));

      // تحويل التوقيت إلى UTC عند الاستعلام من Supabase
      final startUtc = start.toUtc().toIso8601String();
      final endUtc = now.toUtc().toIso8601String();

      print('========== DOCTOR CARS DATA ==========');
      print('START LOCAL: $start');
      print('END LOCAL: $now');
      print('START UTC: $startUtc');
      print('END UTC: $endUtc');

      // السيارات الموجودة حاليًا في جدول car
      final todayCarRecords =
      await client.from('car').select('id');

      // كل السيارات الموجودة حاليًا في جدول waiting_cars
      final waitingCars =
      await client.from('waiting_cars').select('id');

      // السيارات التي تم تحميلها فعليًا خلال آخر 24 ساعة
      // باستخدام loaded_at وليس created_at
      final loadedCars = await client
          .from('new_storage')
          .select('id, loaded_at')
          .gte('loaded_at', startUtc)
          .lte('loaded_at', endUtc);

      // ================= UPDATE DEPARTMENTS =================

      departments[2]['subtitle_2'] = todayCarRecords.length.toString();

      departments[3]['subtitle_2'] = waitingCars.length.toString();

      departments[4]['subtitle_2'] = loadedCars.length.toString();

      print('DOCTOR CARS CURRENT IN CAR: ${todayCarRecords.length}');
      print('DOCTOR WAITING CURRENT: ${waitingCars.length}');
      print('DOCTOR LOADED LAST 24 HOURS: ${loadedCars.length}');
      print('DOCTOR LOADED RECORDS: $loadedCars');
      print('DOCTOR INVENTORY VALUE: $totalInventoryValue');
      print('DOCTOR TOTAL EMPLOYEES SALARY: $totalEmployeesSalary');
      print('========== DOCTOR CARS DATA SUCCESS ==========');

      // ================= PRESIDENT DATA =================

      await getPresidentData();

      if (!isClosed) {
        emit(DoctorSuccessState());
      }
    } catch (e, stackTrace) {
      print('========== DOCTOR DATA ERROR ==========');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');

      if (!isClosed) {
        emit(DoctorErrorState(e.toString()));
      }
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
      'subtitle': 'السيارات الموجودة حاليًا في الكار',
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
      'subtitle': 'السيارات التي تم تحميلها خلال آخر 24 ساعة',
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
