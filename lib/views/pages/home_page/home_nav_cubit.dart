import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeNavCubit extends Cubit<int> {
  HomeNavCubit() : super(0) {
    loadCounts();
  }

  final supabase = Supabase.instance.client;

  int productCount = 0;
  int employeesCount = 0;
  int carsTodayCount = 0;
  int ordersCount = 0;

  Future<void> loadCounts() async {
    try {
      // عدد المنتجات
      final products = await supabase
          .from('glass_products')
          .select('id');

      productCount = products.length;

      // عدد الموظفين
      final employees = await supabase
          .from('employees')
          .select('id');

      employeesCount = employees.length;

      // بداية اليوم ونهايته حسب توقيت الجهاز المحلي
      final now = DateTime.now();

      final startOfDay = DateTime(
        now.year,
        now.month,
        now.day,
      );

      final startOfTomorrow = startOfDay.add(
        const Duration(days: 1),
      );

      // تحويل التوقيت إلى UTC قبل إرساله إلى Supabase
      final startUtc = startOfDay.toUtc().toIso8601String();
      final endUtc = startOfTomorrow.toUtc().toIso8601String();

      // عدد السيارات المسجلة اليوم فقط
      final cars = await supabase
          .from('car')
          .select('id')
          .gte('created_at', startUtc)
          .lt('created_at', endUtc);

      carsTodayCount = cars.length;

      // عدد التعليمات
      final orders = await supabase
          .from('orders')
          .select('id');

      ordersCount = orders.length;

      emit(state + 1);
    } catch (e) {
      debugPrint('HOME NAV COUNTS ERROR: $e');
    }
  }
}