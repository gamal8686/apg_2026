
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'state.dart';

class SalaryCubit extends Cubit<SalaryDoctorState> {
  SalaryCubit() : super(SalaryDoctorInitialState()) {
    getSalaries();
  }

  final client = Supabase.instance.client;

  List<Map<String, dynamic>> allEmployees = [];
  List<Map<String, dynamic>> filteredEmployees = [];

  Future<void> getSalaries() async {
    try {
      emit(SalaryDoctorLoadingState());

      final response = await client
          .from('employees')
          .select('*, salary_details(total_salary)');

      allEmployees = response.map<Map<String, dynamic>>((employee) {
        double total = 0;

        final salaries = employee['salary_details'];

        if (salaries is List) {
          for (final salary in salaries) {
            total += double.tryParse(
              salary['total_salary']?.toString() ?? '0',
            ) ??
                0;
          }
        } else if (salaries is Map) {
          total += double.tryParse(
            salaries['total_salary']?.toString() ?? '0',
          ) ??
              0;
        }

        return {
          'id': employee['id'],
          'name': employee['name'] ?? '',
          'employee_number': employee['employee_number'] ?? '',
          'phone': employee['phone'] ?? '',
          'image': employee['image'] ?? '',
          'total_salary': total,
        };
      }).toList();

      filteredEmployees = List.from(allEmployees);

      emit(SalaryDoctorSuccessState());
    } catch (e) {
      emit(SalaryDoctorErrorState(e.toString()));
    }
  }

  void searchEmployee(String value) {
    filteredEmployees = allEmployees.where((employee) {
      final name = employee['name'].toString().toLowerCase();
      final number =
      employee['employee_number'].toString().toLowerCase();
      final search = value.trim().toLowerCase();

      return name.contains(search) || number.contains(search);
    }).toList();

    emit(SalaryDoctorSuccessState());
  }
}
