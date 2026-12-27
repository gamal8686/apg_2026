
import 'dart:async';

import 'package:company_apg_2026/views/pages/doctor/salary_doctor/view.dart';
import 'package:company_apg_2026/views/pages/doctor/doctor_view/state.dart';
import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    if (_doctorChannel != null) return;

    _doctorChannel = client.channel('doctor-dashboard-updates');

    void refreshDashboard(PostgresChangePayload payload) {
      print('========== DOCTOR REALTIME EVENT ==========');
      print('TABLE: ${payload.table}');
      print('EVENT: ${payload.eventType}');

      _refreshTimer?.cancel();

      _refreshTimer = Timer(const Duration(milliseconds: 300), () {
        if (!isClosed) {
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
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'doctor_salary_items',
      callback: refreshDashboard,
    )
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'doctor_salary_details',
      callback: refreshDashboard,
    )
        .subscribe((status, error) {
      print('DOCTOR REALTIME STATUS: $status');
      print('DOCTOR REALTIME ERROR: $error');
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

  // ================= DOCTOR SALARY DETAILS =================

  List<Map<String, dynamic>> salaryDetails = [];

  String? salaryError;

  Future<void> getDoctorSalaryData() async {
    try {
      salaryError = null;

      final itemsResponse = await client
          .from('doctor_salary_items')
          .select()
          .eq('doctor_id', 1)
          .maybeSingle();

      final typesResponse =
      await client.rpc('get_doctor_salary_item_types');

      final Map<String, String> itemTypes = {};

      if (typesResponse is List) {
        for (final item in typesResponse) {
          if (item is Map) {
            final columnName = item['column_name']?.toString();
            final itemType = item['item_type']?.toString();

            if (columnName != null && columnName.isNotEmpty) {
              itemTypes[columnName] = itemType ?? 'neutral';
            }
          }
        }
      }

      salaryDetails = [];

      if (itemsResponse != null) {
        final excludedColumns = {
          'id',
          'doctor_id',
          'doctor_name',
          'created_at',
          'updated_at',
        };

        itemsResponse.forEach((key, value) {
          if (excludedColumns.contains(key)) return;

          final number = double.tryParse(value?.toString() ?? '');

          // عرض الأعمدة الرقمية فقط باعتبارها بنود مرتب.
          if (number == null) return;

          salaryDetails.add({
            'title': key,
            'amount': number,
            'value': '${_formatMoney(number)} جنيه',
            'type': itemTypes[key] ?? 'neutral',
          });
        });
      }

      // قراءة إجمالي المرتب المحسوب.
      final salaryResponse = await client
          .from('doctor_salary_details')
          .select('total_salary')
          .eq('doctor_id', 1)
          .maybeSingle();

      doctorSalary = double.tryParse(
        salaryResponse?['total_salary']?.toString() ?? '0',
      ) ??
          0;

      print('========== DOCTOR SALARY ==========');
      print('DOCTOR SALARY ITEMS: $salaryDetails');
      print('DOCTOR TOTAL SALARY: $doctorSalary');
    } catch (e, stackTrace) {
      salaryError = e.toString();

      print('========== DOCTOR SALARY ERROR ==========');
      print('ERROR: $e');
      print('STACK TRACE: $stackTrace');
    }
  }

  String _formatMoney(double value) {
    final parts = value.toStringAsFixed(2).split('.');

    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );

    return '$whole.${parts[1]}';
  }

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
  }

  // ================= GET INVENTORY VALUE =================

  Future<void> getInventoryValue() async {
    final products = await client
        .from('glass_products')
        .select('total_bottles_value');

    double total = 0;

    for (final item in products) {
      total += double.tryParse(
        item['total_bottles_value']?.toString() ?? '0',
      ) ??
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

      final now = DateTime.now();
      final start = now.subtract(const Duration(hours: 24));

      final startUtc = start.toUtc().toIso8601String();
      final endUtc = now.toUtc().toIso8601String();

      final todayCarRecords =
      await client.from('car').select('id');

      final waitingCars =
      await client.from('waiting_cars').select('id');

      final loadedCars = await client
          .from('new_storage')
          .select('id, loaded_at')
          .gte('loaded_at', startUtc)
          .lte('loaded_at', endUtc);

      // ================= UPDATE DEPARTMENTS =================

      departments[2]['subtitle_2'] =
          todayCarRecords.length.toString();

      departments[3]['subtitle_2'] =
          waitingCars.length.toString();

      departments[4]['subtitle_2'] =
          loadedCars.length.toString();

      // ================= PRESIDENT DATA =================

      await getPresidentData();

      // ================= DOCTOR SALARY DATA =================

      await getDoctorSalaryData();

      print('DOCTOR CARS CURRENT: ${todayCarRecords.length}');
      print('DOCTOR WAITING CURRENT: ${waitingCars.length}');
      print('DOCTOR LOADED LAST 24 HOURS: ${loadedCars.length}');
      print('DOCTOR INVENTORY VALUE: $totalInventoryValue');
      print('DOCTOR TOTAL EMPLOYEES SALARY: $totalEmployeesSalary');
      print('DOCTOR TOTAL SALARY: $doctorSalary');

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
        break;
    }
  }
}
