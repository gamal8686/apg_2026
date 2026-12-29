
import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:company_apg_2026/views/pages/category/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryInitialState()) {
    init();
  }

  final supabase = Supabase.instance.client;

  int employeesCount = 0;
  int ordersCount = 0;
  int productCount = 0;
  int carCount = 0;

  Map<String, dynamic>? userData;

  bool get isFullAccess {
    final departmentId = int.tryParse(
      userData?['department_id']?.toString() ?? '',
    );

    return departmentId == 1;
  }

  Future<void> init() async {
    if (isClosed) return;

    try {
      emit(CategoryLoadingState());

      await getUserData();
      if (isClosed) return;

      if (userData == null) {
        throw Exception('لم يتم العثور على بيانات الموظف');
      }

      await getEmployeesCount();
      if (isClosed) return;

      await getOrdersCount();
      if (isClosed) return;

      if (isFullAccess) {
        await getProductCount();
        if (isClosed) return;

        await getCarCount();
        if (isClosed) return;
      }

      emit(CategorySuccessState());

      debugPrint('CATEGORY INIT SUCCESS');
      debugPrint('EMPLOYEES COUNT: $employeesCount');
      debugPrint('ORDERS COUNT: $ordersCount');
      debugPrint('PRODUCT COUNT: $productCount');
      debugPrint('CAR COUNT: $carCount');
    } catch (e, stackTrace) {
      debugPrint('CATEGORY INIT ERROR: $e');
      debugPrint('$stackTrace');

      if (!isClosed) {
        emit(CategoryErrorState(e.toString()));
      }
    }
  }

  Future<void> getUserData() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('لا يوجد مستخدم مسجل الدخول');
    }

    final response = await supabase
        .from('employees')
        .select('*, departments(name)')
        .eq('user_id', user.id)
        .maybeSingle();

    if (isClosed) return;

    if (response == null) {
      throw Exception('سجل الموظف غير موجود');
    }

    final imageUrl = await createStorageImageUrl(
      client: supabase,
      value: response['image']?.toString(),
      bucket: 'employees',
    );

    if (isClosed) return;

    userData = {
      ...response,
      'image': imageUrl,
    };

    debugPrint('EMPLOYEE DEPARTMENT ID: ${userData?['department_id']}');
    debugPrint('EMPLOYEE FULL ACCESS: $isFullAccess');
  }

  Future<void> getEmployeesCount() async {
    final response = await supabase
        .from('employees')
        .select('id');

    if (isClosed) return;

    employeesCount = (response as List).length;
  }

  Future<void> getOrdersCount() async {
    final response = await supabase
        .from('orders')
        .select('id');

    if (isClosed) return;

    ordersCount = (response as List).length;
  }

  Future<void> getProductCount() async {
    final response = await supabase
        .from('glass_products')
        .select('id');

    if (isClosed) return;

    productCount = (response as List).length;
  }

  Future<void> getCarCount() async {
    final count = await supabase
        .from('car')
        .count(CountOption.exact);

    if (isClosed) return;

    carCount = count;

    debugPrint('CATEGORY CAR COUNT FROM SUPABASE: $carCount');
  }
}
