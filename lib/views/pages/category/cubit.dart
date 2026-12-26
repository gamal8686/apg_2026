import 'package:company_apg_2026/core/services/storage_image.dart';
import 'package:company_apg_2026/views/pages/category/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryInitialState()) {
    init();
  }

  Future<void> init() async {
    try {
      emit(CategoryLoadingState());
      await createEmployeeIfNotExists();
      await getUserData();
      await getEmployeesCount();
      await getOrdersCount();
      await getProductCount();
      await getCarCount();
      emit(CategorySuccessState());
    } catch (e) {
      emit(CategoryErrorState(e.toString()));
    }
  }

  int employeesCount = 0;
  int ordersCount = 0;
  int productCount = 0;
  int carCount = 0;

  Future<void> getCarCount() async {
    try {
      final count = await Supabase.instance.client
          .from('car')
          .count(CountOption.exact);

      carCount = count;

      debugPrint('CATEGORY CAR COUNT FROM SUPABASE: $carCount');

      emit(CategorySuccessState());
    } catch (e) {
      debugPrint('GET CAR COUNT ERROR: $e');
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void> getProductCount() async {
    try {
      final response = await Supabase.instance.client
          .from('glass_products')
          .select('id');

      productCount = (response as List).length;

      emit(CategorySuccessState());
    } catch (e) {
      print(e);
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void> getOrdersCount() async {
    try {
      final response = await Supabase.instance.client
          .from('orders')
          .select('id');

      ordersCount = (response as List).length;

      emit(CategorySuccessState());
    } catch (e) {
      print(e);
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void> getEmployeesCount() async {
    try {
      final response = await Supabase.instance.client
          .from('employees')
          .select('id');

      employeesCount = (response as List).length;

      emit(CategorySuccessState());
    } catch (e) {
      emit(CategoryErrorState(e.toString()));
    }
  }

  Future<void> createEmployeeIfNotExists() async {
    try {
      final user = Supabase.instance.client.auth.currentUser!.id;

      if (user == null) return;

      final res = await Supabase.instance.client
          .from('employees')
          .select()
          .eq('user_id', user)
          .maybeSingle();

      if (res == null) {
        await Supabase.instance.client.from('employees').insert({
          'user_id': user,
          'name': '',
          'phone': '',
          'address': '',
        });
      }
    } catch (e) {
      debugPrint('createEmployeeIfNotExists Error: $e');
      emit(CategoryErrorState(e.toString()));
    }
  }

  Map<String, dynamic>? userData;

  Future<void> getUserData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser!.id;

      final response = await Supabase.instance.client
          .from('employees')
          .select()
          .eq('user_id', user)
          .single();

      userData = {
        ...response,
        'image': await createStorageImageUrl(
          client: Supabase.instance.client,
          value: response['image']?.toString(),
          bucket: 'employees',
        ),
      };
    } catch (e) {
      emit(CategoryErrorState(e.toString()));
    }
  }
}
