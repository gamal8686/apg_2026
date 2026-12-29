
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

  // المنتج النهائي فقط له صلاحية كاملة.
  bool get isFullAccess {
    final departmentId = int.tryParse(
      userData?['department_id']?.toString() ?? '',
    );

    return departmentId == 1;
  }

  Future<void> init() async {
    try {
      if (isClosed) return;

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

      // لا نحمل بيانات الإنتاج والسيارات للأقسام المحدودة.
      if (isFullAccess) {
        await getProductCount();
        if (isClosed) return;

        await getCarCount();
        if (isClosed) return;
      }

      emit(CategorySuccessState());
    } catch (e) {
      debugPrint('CATEGORY INIT ERROR: $e');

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
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    if (response == null) {
      throw Exception('سجل الموظف غير موجود');
    }

    // جلب اسم الوظيفة/القسم من جدول departments.
    String departmentName = '';

    final departmentId = int.tryParse(
      response['department_id']?.toString() ?? '',
    );

    if (departmentId != null) {
      final departmentResponse = await supabase
          .from('departments')
          .select('name')
          .eq('id', departmentId)
          .maybeSingle();

      departmentName =
          departmentResponse?['name']?.toString() ?? '';
    }

    if (isClosed) return;

    final imageUrl = await createStorageImageUrl(
      client: supabase,
      value: response['image']?.toString(),
      bucket: 'employees',
    );

    if (isClosed) return;

    userData = {
      ...response,
      'image': imageUrl,
      'department_name': departmentName,
    };

    debugPrint('EMPLOYEE DEPARTMENT ID: ${userData?['department_id']}');
    debugPrint('EMPLOYEE DEPARTMENT NAME: ${userData?['department_name']}');
    debugPrint('EMPLOYEE FULL ACCESS: $isFullAccess');
  }

  Future<void> getEmployeesCount() async {
    try {
      final response = await supabase
          .from('employees')
          .select('id');

      employeesCount = (response as List).length;
    } catch (e) {
      debugPrint('GET EMPLOYEES COUNT ERROR: $e');
      rethrow;
    }
  }

  Future<void> getOrdersCount() async {
    try {
      final response = await supabase
          .from('orders')
          .select('id');

      ordersCount = (response as List).length;
    } catch (e) {
      debugPrint('GET ORDERS COUNT ERROR: $e');
      rethrow;
    }
  }

  Future<void> getProductCount() async {
    try {
      final response = await supabase
          .from('glass_products')
          .select('id');

      productCount = (response as List).length;
    } catch (e) {
      debugPrint('GET PRODUCT COUNT ERROR: $e');
      rethrow;
    }
  }

  Future<void> getCarCount() async {
    try {
      final count = await supabase
          .from('car')
          .count(CountOption.exact);

      carCount = count;

      debugPrint('CATEGORY CAR COUNT FROM SUPABASE: $carCount');
    } catch (e) {
      debugPrint('GET CAR COUNT ERROR: $e');
      rethrow;
    }
  }
}
