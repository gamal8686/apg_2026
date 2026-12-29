
import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'state.dart';
import 'model.dart';

class EmployerCubit extends Cubit<EmployerState> {
  EmployerCubit() : super(EmployerInitialState()) {
    init();
  }

  List<DepartmentModel> departments = [];
  List<EmployeeModel> allEmployees = [];
  List<EmployeeModel> filteredEmployees = [];
  int page = 0;
  final int limit = 10;
  int? selectedIndex;

  Future<void> init() async {
    await getDepartments();
    await getEmployees();
  }

  Future<void> getDepartments() async {
    final response = await Supabase.instance.client
        .from('departments')
        .select();

    departments = (response as List)
        .map((e) => DepartmentModel.fromJson(e))
        .toList();

    emit(EmployerSuccessState());
  }

  Future<void> getEmployees() async {
    emit(EmployerLoadingState());

    final response = await Supabase.instance.client
        .from('employees')
        .select('*, departments(name)');

    allEmployees = await Future.wait(
      (response as List).map((e) async {
        final employee = EmployeeModel.fromJson(
          Map<String, dynamic>.from(e),
        );

        final image = await createStorageImageUrl(
          client: Supabase.instance.client,
          value: employee.image,
          bucket: 'employees',
        );

        return employee.copyWith(image: image);
      }),
    );

    filteredEmployees = List.from(allEmployees);

    emit(EmployerSuccessState());
  }

  void changeDepartment(int index) {
    selectedIndex = index;

    final departmentName = departments[index].name;

    filteredEmployees = allEmployees.where((e) {
      return e.department.trim().toLowerCase() ==
          departmentName.trim().toLowerCase();
    }).toList();

    emit(EmployerSuccessState());
  }

  void reset() {
    selectedIndex = 0;
    filteredEmployees = List.from(allEmployees);
    emit(EmployerSuccessState());
  }

  Future<void> searchEmployee(String value) async {
    if (value.isEmpty) {
      page = 0;
      getEmployees();
      return;
    }

    emit(EmployerLoadingState());

    final response = await Supabase.instance.client
        .from('employees')
        .select('*, departments(name)')
        .or('employee_number.ilike.%$value%,name.ilike.%$value%');

    filteredEmployees = await Future.wait(
      (response as List).map((e) async {
        final employee = EmployeeModel.fromJson(
          Map<String, dynamic>.from(e),
        );

        final image = await createStorageImageUrl(
          client: Supabase.instance.client,
          value: employee.image,
          bucket: 'employees',
        );

        return employee.copyWith(image: image);
      }),
    );

    emit(EmployerSuccessState());
  }
}
